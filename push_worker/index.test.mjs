// Runs the worker against pretend Google servers: node --test push_worker/index.test.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

const source = readFileSync(new URL('./index.js', import.meta.url), 'utf8');
const worker = (await import('data:text/javascript;base64,' + Buffer.from(source).toString('base64'))).default;

const b64 = (v) => Buffer.from(typeof v === 'string' ? v : JSON.stringify(v)).toString('base64url');
const pair = await crypto.subtle.generateKey(
  { name: 'RSASSA-PKCS1-v1_5', modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: 'SHA-256' },
  true, ['sign', 'verify'],
);
const jwk = { ...(await crypto.subtle.exportKey('jwk', pair.publicKey)), kid: 'k1' };
const pem = Buffer.from(await crypto.subtle.exportKey('pkcs8', pair.privateKey)).toString('base64');
const env = {
  FIREBASE_PROJECT_ID: 'demo',
  SERVICE_ACCOUNT: JSON.stringify({ client_email: 'a@b.c', private_key: `-----BEGIN PRIVATE KEY-----\n${pem}\n-----END PRIVATE KEY-----` }),
};

async function idToken(uid) {
  const now = Math.floor(Date.now() / 1000);
  const body = b64({ alg: 'RS256', kid: 'k1' }) + '.' +
    b64({ aud: 'demo', iss: 'https://securetoken.google.com/demo', sub: uid, iat: now, exp: now + 600 });
  const sig = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', pair.privateKey, new TextEncoder().encode(body));
  return body + '.' + Buffer.from(sig).toString('base64url');
}

/// A HUSS from alice to bob, whose phone answers with [fcm].
function world(fcm) {
  const markers = new Set();
  const tokens = new Set(['tok1']);
  let pushes = 0;
  globalThis.fetch = async (input, init = {}) => {
    const url = String(input), method = init.method || 'GET';
    const ok = (o, status = 200) => new Response(JSON.stringify(o), { status });
    if (url.includes('/jwk/')) return ok({ keys: [jwk] });
    if (url.includes('oauth2')) return ok({ access_token: 't', expires_in: 3600 });
    if (url.includes('fcm.googleapis')) { pushes++; return fcm(pushes); }
    const path = url.split('/documents/')[1];
    if (method === 'POST') {
      const id = path.split('documentId=')[1];
      if (markers.has(id)) return ok({}, 409);
      markers.add(id);
      return ok({});
    }
    if (method === 'DELETE') {
      if (path.includes('/tokens/')) tokens.delete(path.split('/').pop());
      else markers.delete(path.split('/').pop());
      return ok({});
    }
    if (path.startsWith('huss/')) {
      return ok({ fields: { from: { stringValue: 'alice' }, to: { stringValue: 'bob' }, createdAt: { timestampValue: new Date().toISOString() } } });
    }
    if (path.includes('/tokens')) {
      return ok({ documents: [...tokens].map((t) => ({ name: `projects/demo/databases/(default)/documents/userDevices/bob/tokens/${t}`, fields: { token: { stringValue: t } } })) });
    }
    return ok({ fields: {} });
  };
  return { markers, tokens, get pushes() { return pushes; } };
}

const huss = async (uid = 'alice') => worker.fetch(new Request('https://w/huss', {
  method: 'POST',
  headers: { authorization: `Bearer ${await idToken(uid)}` },
  body: JSON.stringify({ eventId: 'event_0001' }),
}), env);
const refusal = (status, details) => new Response(JSON.stringify({ error: { details } }), { status });

test('a HUSS is pushed once, however often it is asked for', async () => {
  const w = world(() => new Response('{}'));
  assert.deepEqual(await (await huss()).json(), { sent: 1 });
  assert.deepEqual(await (await huss()).json(), { sent: 0, duplicate: true });
  assert.equal(w.pushes, 1);
});

test('when FCM is down the app can ask again and it arrives', async () => {
  const w = world((n) => (n === 1 ? refusal(503, []) : new Response('{}')));
  assert.equal((await huss()).status, 503);
  assert.equal(w.tokens.size, 1);
  assert.deepEqual(await (await huss()).json(), { sent: 1 });
});

test('an uninstalled phone is forgotten, a bad message forgets nobody', async () => {
  const gone = world(() => refusal(404, [{ errorCode: 'UNREGISTERED' }]));
  assert.deepEqual(await (await huss()).json(), { sent: 0 });
  assert.equal(gone.tokens.size, 0);
  const bad = world(() => refusal(400, [{ errorCode: 'INVALID_ARGUMENT' }, { fieldViolations: [{ field: 'message.android' }] }]));
  assert.equal((await huss()).status, 503);
  assert.equal(bad.tokens.size, 1);
});

test('nobody pushes for someone else', async () => {
  world(() => new Response('{}'));
  assert.equal((await huss('mallory')).status, 403);
});
