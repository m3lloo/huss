// HUSS push gateway. Runs on Cloudflare Workers' free plan and replaces the
// Cloud Function that Firebase would only allow on the paid Blaze plan.
//
//   POST /huss   Authorization: Bearer <Firebase ID token>   {"eventId": "..."}
//
// It trusts nothing from the app except the sign-in token: the HUSS event is
// read from Firestore, so it must exist, be from the caller, be fresh, and
// each event is pushed at most once.

const CHANNEL_ID = 'huss_alerts_v1';
const SILENT_CHANNEL_ID = 'huss_silent_v1';
const SOCIAL_CHANNEL_ID = 'huss_social_v1';
const MAX_EVENT_AGE_MS = 60_000;
// Whoever has my code can ask, cancel and ask again: that rings once an hour.
const REQUEST_EVERY_MS = 60 * 60_000;
const JWKS_URL =
  'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com';

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    if (request.method !== 'POST' || !['/huss', '/connection', '/reaction'].includes(url.pathname)) {
      return json({ error: 'not found' }, 404);
    }
    // The phone may be gone before the answer (the home-screen widget stops
    // right away): finish the push anyway.
    const finish = (work) => {
      if (ctx && ctx.waitUntil) ctx.waitUntil(work.catch(() => {}));
      return work;
    };
    try {
      const uid = await verifyIdToken(request.headers.get('authorization'), env);
      const body = await request.json().catch(() => ({}));
      if (url.pathname === '/reaction') {
        const id = body.hussId;
        if (typeof id !== 'string' || !/^[A-Za-z0-9_-]{8,64}$/.test(id)) {
          return json({ error: 'bad request' }, 400);
        }
        return json(await finish(deliverReaction(env, uid, id)));
      }
      if (url.pathname === '/connection') {
        const id = body.connectionId;
        if (typeof id !== 'string' || !/^[A-Za-z0-9_-]{3,140}$/.test(id) || !['request', 'accepted'].includes(body.kind)) {
          return json({ error: 'bad request' }, 400);
        }
        return json(await finish(deliverConnection(env, uid, id, body.kind)));
      }
      const eventId = body.eventId;
      if (typeof eventId !== 'string' || !/^[A-Za-z0-9_-]{8,64}$/.test(eventId)) {
        return json({ error: 'bad event' }, 400);
      }
      return json(await finish(deliver(env, uid, eventId)));
    } catch (e) {
      if (e instanceof HttpError) return json({ error: e.message }, e.status);
      console.log('push error', e && e.message);
      return json({ error: 'server error' }, 500);
    }
  },
};

class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

const json = (obj, status = 200) =>
  new Response(JSON.stringify(obj), {
    status,
    headers: { 'content-type': 'application/json' },
  });

// ---------- Firebase ID token verification ----------

const b64urlToBytes = (s) => {
  s = s.replace(/-/g, '+').replace(/_/g, '/');
  s += '='.repeat((4 - (s.length % 4)) % 4);
  return Uint8Array.from(atob(s), (c) => c.charCodeAt(0));
};
const b64urlToJson = (s) => JSON.parse(new TextDecoder().decode(b64urlToBytes(s)));
const bytesToB64url = (buf) =>
  btoa(String.fromCharCode(...new Uint8Array(buf)))
    .replace(/\+/g, '-')
    .replace(/\//g, '_')
    .replace(/=+$/, '');

async function verifyIdToken(header, env) {
  const m = /^Bearer (.+)$/.exec(header || '');
  if (!m) throw new HttpError(401, 'missing token');
  const parts = m[1].split('.');
  if (parts.length !== 3) throw new HttpError(401, 'bad token');
  let head, claims;
  try {
    head = b64urlToJson(parts[0]);
    claims = b64urlToJson(parts[1]);
  } catch {
    throw new HttpError(401, 'bad token');
  }
  if (head.alg !== 'RS256') throw new HttpError(401, 'bad token');

  const jwks = await (await fetch(JWKS_URL, { cf: { cacheTtl: 3600, cacheEverything: true } })).json();
  const jwk = jwks.keys.find((k) => k.kid === head.kid);
  if (!jwk) throw new HttpError(401, 'bad token');
  const key = await crypto.subtle.importKey(
    'jwk', jwk, { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' }, false, ['verify'],
  );
  const ok = await crypto.subtle.verify(
    'RSASSA-PKCS1-v1_5', key, b64urlToBytes(parts[2]),
    new TextEncoder().encode(parts[0] + '.' + parts[1]),
  );
  const now = Math.floor(Date.now() / 1000);
  const pid = env.FIREBASE_PROJECT_ID;
  if (
    !ok || claims.aud !== pid || claims.iss !== `https://securetoken.google.com/${pid}` ||
    !claims.sub || claims.exp < now || claims.iat > now + 60
  ) {
    throw new HttpError(401, 'bad token');
  }
  return claims.sub;
}

// ---------- Google service-account access token ----------

let cachedToken = null; // { value, expiresAt }

async function accessToken(env) {
  if (cachedToken && cachedToken.expiresAt > Date.now() + 60_000) return cachedToken.value;
  const sa = JSON.parse(env.SERVICE_ACCOUNT);
  const now = Math.floor(Date.now() / 1000);
  const enc = (o) => bytesToB64url(new TextEncoder().encode(JSON.stringify(o)));
  const unsigned =
    enc({ alg: 'RS256', typ: 'JWT' }) + '.' +
    enc({
      iss: sa.client_email,
      scope: 'https://www.googleapis.com/auth/datastore https://www.googleapis.com/auth/firebase.messaging',
      aud: 'https://oauth2.googleapis.com/token',
      iat: now,
      exp: now + 3600,
    });
  const pem = sa.private_key.replace(/-----[^-]+-----/g, '').replace(/\s+/g, '');
  const key = await crypto.subtle.importKey(
    'pkcs8', Uint8Array.from(atob(pem), (c) => c.charCodeAt(0)),
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' }, false, ['sign'],
  );
  const sig = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', key, new TextEncoder().encode(unsigned));
  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'content-type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: unsigned + '.' + bytesToB64url(sig),
    }),
  });
  if (!res.ok) throw new Error('service account token failed ' + res.status);
  const data = await res.json();
  cachedToken = { value: data.access_token, expiresAt: Date.now() + data.expires_in * 1000 };
  return cachedToken.value;
}

// ---------- Firestore REST ----------

const fsBase = (env) =>
  `https://firestore.googleapis.com/v1/projects/${env.FIREBASE_PROJECT_ID}/databases/(default)/documents`;

async function fs(env, method, path, body) {
  return fetch(`${fsBase(env)}/${path}`, {
    method,
    headers: {
      authorization: `Bearer ${await accessToken(env)}`,
      'content-type': 'application/json',
    },
    body: body ? JSON.stringify(body) : undefined,
  });
}

// ---------- The delivery ----------

// Creating the marker fails if it already exists, so each event pushes once.
// With [every] the marker counts again when it is that old.
async function claim(env, collection, id, every) {
  const body = { fields: { at: { timestampValue: new Date().toISOString() } } };
  const mark = await fs(env, 'POST', `${collection}?documentId=${id}`, body);
  if (mark.status !== 409) {
    if (!mark.ok) throw new Error('marker ' + mark.status);
    return true;
  }
  if (!every) return false;
  const res = await fs(env, 'GET', `${collection}/${id}`);
  if (!res.ok) throw new Error('marker read ' + res.status);
  const old = await res.json();
  if (Date.now() - Date.parse(old.fields.at.timestampValue) < every) return false;
  // Two at the same moment: only the first one still finds it as it was.
  const took = await fs(
    env, 'PATCH',
    `${collection}/${id}?currentDocument.updateTime=${encodeURIComponent(old.updateTime)}`,
    body,
  );
  if (took.status === 400 || took.status === 409) return false;
  if (!took.ok) throw new Error('marker ' + took.status);
  return true;
}

// Pushes behind a marker. If nothing got through because a server had trouble,
// the marker is taken back so the app can ask again.
async function pushOnce(env, collection, id, push, every) {
  if (!(await claim(env, collection, id, every))) return { sent: 0, duplicate: true };
  try {
    return { sent: await push() };
  } catch (e) {
    await fs(env, 'DELETE', `${collection}/${id}`).catch(() => {});
    console.log('push failed', e && e.message);
    throw new HttpError(503, 'try again');
  }
}

// Whether FCM says this token itself is dead. A 400 can also mean the message
// was wrong, and that must not unregister anybody's phone.
async function tokenIsDead(res) {
  if (res.status !== 404 && res.status !== 400) return false;
  const err = ((await res.json().catch(() => ({}))) || {}).error || {};
  const details = err.details || [];
  if (details.some((d) => d.errorCode === 'UNREGISTERED')) return true;
  return details.some((d) => (d.fieldViolations || []).some((v) => v.field === 'message.token'));
}

async function displayName(env, uid) {
  const res = await fs(env, 'GET', `users/${uid}`);
  const f = res.ok ? (await res.json()).fields || {} : {};
  return (f.displayName && f.displayName.stringValue) || 'Someone';
}

// Sound off or quiet hours => the same notification on a channel with no sound.
async function isSilent(env, uid) {
  const res = await fs(env, 'GET', `userSettings/${uid}`);
  if (!res.ok) return false;
  const f = (await res.json()).fields || {};
  const int = (k, d) => (f[k] && f[k].integerValue !== undefined ? Number(f[k].integerValue) : d);
  const bool = (k, d) => (f[k] && f[k].booleanValue !== undefined ? f[k].booleanValue : d);
  if (!bool('soundEnabled', true)) return true;
  if (bool('quietEnabled', false)) {
    const start = int('quietStart', 1320);
    const end = int('quietEnd', 420);
    const local = (Math.floor(Date.now() / 60000) + int('tzOffset', 0) + 1440 * 2) % 1440;
    if (start !== end) {
      const inside = start < end ? local >= start && local < end : local >= start || local < end;
      if (inside) return true;
    }
  }
  return false;
}

// `data` must not have a key called `from`: FCM keeps that word for itself, and
// refuses the message or takes it out.
async function pushTo(env, to, { title, body, data, channel, sound }) {
  const tokRes = await fs(env, 'GET', `userDevices/${to}/tokens?pageSize=20`);
  if (!tokRes.ok) throw new Error('tokens ' + tokRes.status);
  const docs = (await tokRes.json()).documents || [];
  let sent = 0;
  let trouble = 0;
  for (const d of docs) {
    const token = d.fields && d.fields.token && d.fields.token.stringValue;
    if (!token) continue;
    const notification = { channel_id: channel };
    if (sound) notification.sound = sound;
    // Trouble with one phone is not the end for the others, and must not make
    // the app ask again for one that already rang.
    try {
      const res = await fetch(
        `https://fcm.googleapis.com/v1/projects/${env.FIREBASE_PROJECT_ID}/messages:send`,
        {
          method: 'POST',
          headers: {
            authorization: `Bearer ${await accessToken(env)}`,
            'content-type': 'application/json',
          },
          body: JSON.stringify({
            message: {
              token,
              notification: { title, body },
              data,
              android: { priority: 'HIGH', ttl: '60s', notification },
            },
          }),
        },
      );
      if (res.ok) {
        sent++;
      } else if (await tokenIsDead(res)) {
        // Uninstalled app or rotated token: forget it.
        await fs(env, 'DELETE', d.name.split('/documents/')[1]).catch(() => {});
      } else {
        console.log('fcm refused', res.status);
        trouble++;
      }
    } catch (e) {
      console.log('fcm not reached', e && e.message);
      trouble++;
    }
  }
  if (sent === 0 && trouble > 0) throw new Error('fcm unavailable');
  return sent;
}

async function deliver(env, uid, eventId) {
  const evRes = await fs(env, 'GET', `huss/${eventId}`);
  if (evRes.status === 404) throw new HttpError(404, 'no such huss');
  if (!evRes.ok) throw new Error('event read ' + evRes.status);
  const f = (await evRes.json()).fields || {};
  const from = f.from && f.from.stringValue;
  const to = f.to && f.to.stringValue;
  const note = f.note && f.note.stringValue ? f.note.stringValue.slice(0, 80) : '';
  const created = f.createdAt && f.createdAt.timestampValue;
  if (from !== uid || !to) throw new HttpError(403, 'not your huss');
  if (!created || Date.now() - Date.parse(created) > MAX_EVENT_AGE_MS) {
    throw new HttpError(410, 'too old');
  }
  return pushOnce(env, 'hussPushes', eventId, async () => {
    const name = await displayName(env, uid);
    const silent = await isSilent(env, to);
    return pushTo(env, to, {
      title: 'HUSS HUSS HUSS',
      body: note ? `${name} HUSSed you: ${note}` : `${name} HUSSed you!`,
      data: { type: 'huss', eventId, sender: uid },
      channel: silent ? SILENT_CHANNEL_ID : CHANNEL_ID,
      sound: silent ? undefined : 'huss_notification',
    });
  });
}

// Connection request received / request accepted.
async function deliverConnection(env, uid, connectionId, kind) {
  const res = await fs(env, 'GET', `connections/${connectionId}`);
  if (res.status === 404) throw new HttpError(404, 'no such connection');
  if (!res.ok) throw new Error('connection read ' + res.status);
  const doc = await res.json();
  const f = doc.fields || {};
  const members = ((f.members && f.members.arrayValue.values) || []).map((v) => v.stringValue);
  const requester = f.requesterId && f.requesterId.stringValue;
  const status = f.status && f.status.stringValue;
  const stamp = f.updatedAt && f.updatedAt.timestampValue;
  if (!members.includes(uid)) throw new HttpError(403, 'not yours');
  if (!stamp || Date.now() - Date.parse(stamp) > MAX_EVENT_AGE_MS) throw new HttpError(410, 'too old');
  const other = members.find((m) => m !== uid);

  let body;
  if (kind === 'request') {
    if (requester !== uid || status !== 'pending') throw new HttpError(403, 'not a request from you');
    body = `${await displayName(env, uid)} wants to connect on HUSS`;
  } else {
    if (requester === uid || status !== 'accepted') throw new HttpError(403, 'not an acceptance by you');
    body = `${await displayName(env, uid)} accepted your request`;
  }
  const to = other;
  const key = `${connectionId}_${kind}_${kind === 'request' ? uid : Date.parse(stamp)}`.replace(/[^A-Za-z0-9_-]/g, '_');
  return pushOnce(env, 'connectionPushes', key, async () => pushTo(env, to, {
    title: 'HUSS',
    body,
    data: { type: 'connection', kind, sender: uid },
    channel: (await isSilent(env, to)) ? SILENT_CHANNEL_ID : SOCIAL_CHANNEL_ID,
  }), kind === 'request' ? REQUEST_EVERY_MS : undefined);
}

const REACTION_LABELS = { huss_back: 'HUSS BACK!', laugh: '\u{1F602}', eyes: '\u{1F440}', fire: '\u{1F525}', bruh: 'BRUH' };

// Someone reacted to a HUSS I sent. The reaction document is the proof.
async function deliverReaction(env, uid, hussId) {
  const res = await fs(env, 'GET', `reactions/${hussId}_${uid}`);
  if (res.status === 404) throw new HttpError(404, 'no such reaction');
  if (!res.ok) throw new Error('reaction read ' + res.status);
  const f = (await res.json()).fields || {};
  const from = f.from && f.from.stringValue;
  const to = f.to && f.to.stringValue;
  const emoji = f.emoji && f.emoji.stringValue;
  const created = f.createdAt && f.createdAt.timestampValue;
  if (from !== uid || !to || !REACTION_LABELS[emoji]) throw new HttpError(403, 'not your reaction');
  if (!created || Date.now() - Date.parse(created) > MAX_EVENT_AGE_MS) throw new HttpError(410, 'too old');
  return pushOnce(env, 'reactionPushes', `${hussId}_${uid}`, async () => {
    const name = await displayName(env, uid);
    return pushTo(env, to, {
      title: 'HUSS',
      body: `${name} reacted ${REACTION_LABELS[emoji]} to your HUSS`,
      data: { type: 'reaction', hussId, sender: uid },
      channel: (await isSilent(env, to)) ? SILENT_CHANNEL_ID : SOCIAL_CHANNEL_ID,
    });
  });
}
