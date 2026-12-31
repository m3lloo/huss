import { test, before, after, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import { Bytes, runTransaction, doc, getDoc, setDoc, updateDoc, deleteDoc, addDoc, writeBatch, serverTimestamp, getDocs, collection, query, where, limit } from 'firebase/firestore';

let env;
before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-huss',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

const avatar = { skin: 0, hair: 1, hairColor: 2, shirt: 3, pants: 1, accessory: 0 };
const profile = (uid, username, code, over = {}) => ({
  uid, username, displayName: 'Mello', status: '', hussCode: code, avatar,
  isActive: true, createdAt: serverTimestamp(), updatedAt: serverTimestamp(), ...over,
});

// Mirrors the app's createProfile transaction.
async function register(db, uid, username, code, over = {}) {
  const b = writeBatch(db);
  b.set(doc(db, 'usernames', username), { uid, createdAt: serverTimestamp() });
  b.set(doc(db, 'userCodes', code), { uid, createdAt: serverTimestamp() });
  b.set(doc(db, 'users', uid), profile(uid, username, code, over));
  return b.commit();
}

test('a user can register with a username and code', async () => {
  const db = env.authenticatedContext('alice').firestore();
  await assertSucceeds(register(db, 'alice', 'alice_1', '482917'));
});

test('signed-out users can do nothing', async () => {
  const db = env.unauthenticatedContext().firestore();
  await assertFails(register(db, 'alice', 'alice_1', '482917'));
  await assertFails(getDoc(doc(db, 'users', 'alice')));
});

test('cannot register as someone else', async () => {
  const db = env.authenticatedContext('mallory').firestore();
  await assertFails(register(db, 'alice', 'alice_1', '482917'));
});

test('a taken username cannot be claimed by another user', async () => {
  await assertSucceeds(register(env.authenticatedContext('alice').firestore(), 'alice', 'dupe', '482917'));
  await assertFails(register(env.authenticatedContext('bob').firestore(), 'bob', 'dupe', '555555'));
});

test('a taken code cannot be claimed by another user', async () => {
  await assertSucceeds(register(env.authenticatedContext('alice').firestore(), 'alice', 'alice_1', '482917'));
  await assertFails(register(env.authenticatedContext('bob').firestore(), 'bob', 'bob_1', '482917'));
});

test('a profile without its reservations is refused', async () => {
  const db = env.authenticatedContext('alice').firestore();
  await assertFails(setDoc(doc(db, 'users', 'alice'), profile('alice', 'alice_1', '482917')));
});

test('a reservation cannot point at a username the profile does not use', async () => {
  const db = env.authenticatedContext('alice').firestore();
  const b = writeBatch(db);
  b.set(doc(db, 'usernames', 'squatted'), { uid: 'alice', createdAt: serverTimestamp() });
  b.set(doc(db, 'userCodes', '482917'), { uid: 'alice', createdAt: serverTimestamp() });
  b.set(doc(db, 'users', 'alice'), profile('alice', 'alice_1', '482917'));
  await assertFails(b.commit());
});

test('invalid usernames, codes and avatars are refused', async () => {
  const db = env.authenticatedContext('alice').firestore();
  await assertFails(register(db, 'alice', 'Bad Name', '482917'));
  await assertFails(register(db, 'alice', 'ab', '482917'));
  await assertFails(register(db, 'alice', 'alice_1', '012345'));
  await assertFails(register(db, 'alice', 'alice_1', '48291'));
  await assertFails(register(db, 'alice', 'alice_1', '482917', { avatar: { ...avatar, skin: 99 } }));
  await assertFails(register(db, 'alice', 'alice_1', '482917', { displayName: '' }));
  await assertFails(register(db, 'alice', 'alice_1', '482917', { status: 'x'.repeat(61) }));
  await assertFails(register(db, 'alice', 'alice_1', '482917', { isAdmin: true }));
});

test('new avatar fields (body, face, outfit) are accepted when valid and refused when not', async () => {
  const full = { ...avatar, body: 1, face: 13, top: 37, bottom: 16, shoes: 17, hair: 21, accessory: 40, skin: 9, shirt: 27 };
  await assertSucceeds(register(env.authenticatedContext('alice').firestore(), 'alice', 'alice_1', '482917', { avatar: full }));
  const bob = env.authenticatedContext('bob').firestore();
  await assertFails(register(bob, 'bob', 'bob_1', '222222', { avatar: { ...full, body: 3 } }));
  await assertFails(register(bob, 'bob', 'bob_1', '222222', { avatar: { ...full, face: 14 } }));
  await assertFails(register(bob, 'bob', 'bob_1', '222222', { avatar: { ...full, top: 38 } }));
  await assertFails(register(bob, 'bob', 'bob_1', '222222', { avatar: { ...full, shoes: 18 } }));
  await assertFails(register(bob, 'bob', 'bob_1', '222222', { avatar: { ...full, hair: 22 } }));
  await assertFails(register(bob, 'bob', 'bob_1', '222222', { avatar: { ...full, shoes: -1 } }));
  await assertFails(register(bob, 'bob', 'bob_1', '222222', { avatar: { ...full, cape: 1 } }));
});

test('profiles and reservations can be read one at a time but never listed', async () => {
  await assertSucceeds(register(env.authenticatedContext('alice').firestore(), 'alice', 'alice_1', '482917'));
  const bob = env.authenticatedContext('bob').firestore();
  await assertSucceeds(getDoc(doc(bob, 'users', 'alice')));
  await assertSucceeds(getDoc(doc(bob, 'usernames', 'alice_1')));
  await assertSucceeds(getDoc(doc(bob, 'userCodes', '482917')));
  await assertFails(getDocs(collection(bob, 'users')));
  await assertFails(getDocs(collection(bob, 'usernames')));
  await assertFails(getDocs(collection(bob, 'userCodes')));
});

test('owner can edit display fields but not identity, and others cannot edit', async () => {
  await assertSucceeds(register(env.authenticatedContext('alice').firestore(), 'alice', 'alice_1', '482917'));
  const alice = env.authenticatedContext('alice').firestore();
  const ref = doc(alice, 'users', 'alice');
  const base = (await getDoc(ref)).data();
  const edit = (over) => setDoc(ref, { ...base, updatedAt: serverTimestamp(), ...over });
  await assertSucceeds(edit({ displayName: 'New Name', status: 'hi' }));
  await assertFails(edit({ username: 'stolen_name' }));
  await assertFails(edit({ uid: 'bob' }));
  await assertFails(edit({ hussCode: '999999' })); // not reserved
  await assertFails(setDoc(doc(env.authenticatedContext('bob').firestore(), 'users', 'alice'), { ...base, displayName: 'pwn', updatedAt: serverTimestamp() }));
});

test('regenerating a code reserves the new one and frees the old one', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  await assertSucceeds(register(alice, 'alice', 'alice_1', '482917'));
  const base = (await getDoc(doc(alice, 'users', 'alice'))).data();
  const b = writeBatch(alice);
  b.set(doc(alice, 'userCodes', '731904'), { uid: 'alice', createdAt: serverTimestamp() });
  b.delete(doc(alice, 'userCodes', '482917'));
  b.set(doc(alice, 'users', 'alice'), { ...base, hussCode: '731904', updatedAt: serverTimestamp() });
  await assertSucceeds(b.commit());
  // The freed code can now be taken by someone else.
  await assertSucceeds(register(env.authenticatedContext('bob').firestore(), 'bob', 'bob_1', '482917'));
});

test("nobody can delete someone else's reservation or profile", async () => {
  await assertSucceeds(register(env.authenticatedContext('alice').firestore(), 'alice', 'alice_1', '482917'));
  const bob = env.authenticatedContext('bob').firestore();
  const { deleteDoc } = await import('firebase/firestore');
  await assertFails(deleteDoc(doc(bob, 'usernames', 'alice_1')));
  await assertFails(deleteDoc(doc(bob, 'userCodes', '482917')));
  await assertFails(deleteDoc(doc(bob, 'users', 'alice')));
});

test('unknown collections are denied', async () => {
  const db = env.authenticatedContext('alice').firestore();
  await assertFails(setDoc(doc(db, 'whatever', 'x'), { a: 1 }));
  await assertFails(getDoc(doc(db, 'whatever', 'x')));
});

// ---- Connections ----
const ask = (db, from, to, over = {}) => {
  const members = [from, to].sort();
  return setDoc(doc(db, 'connections', members.join('_')), {
    members, requesterId: from, status: 'pending',
    createdAt: serverTimestamp(), updatedAt: serverTimestamp(), ...over,
  });
};
const connRef = (db) => doc(db, 'connections', 'alice_bob');

test('a user can send a request and only the two members can read it', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  await assertSucceeds(ask(alice, 'alice', 'bob'));
  await assertSucceeds(getDoc(connRef(env.authenticatedContext('bob').firestore())));
  await assertFails(getDoc(connRef(env.authenticatedContext('eve').firestore())));
  const mine = (uid) => getDocs(query(collection(env.authenticatedContext(uid).firestore(), 'connections'), where('members', 'array-contains', uid)));
  assert.equal((await assertSucceeds(mine('bob'))).size, 1);
  assert.equal((await assertSucceeds(mine('eve'))).size, 0);
  await assertFails(getDocs(collection(env.authenticatedContext('eve').firestore(), 'connections')));
});

test('requests must be honest: own uid, pending, correct id, two distinct members', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  await assertFails(ask(alice, 'bob', 'alice'));                                  // not the requester
  await assertFails(ask(alice, 'alice', 'bob', { status: 'accepted' }));          // pre-accepted
  await assertFails(ask(alice, 'alice', 'alice'));                                // self
  await assertFails(setDoc(doc(alice, 'connections', 'wrong_id'), { members: ['alice', 'bob'], requesterId: 'alice', status: 'pending', createdAt: serverTimestamp(), updatedAt: serverTimestamp() }));
  await assertFails(ask(env.authenticatedContext('eve').firestore(), 'alice', 'bob')); // forging someone else's
  await assertFails(ask(env.unauthenticatedContext().firestore(), 'alice', 'bob'));
});

test('only the invited user can accept, and nothing else may change', async () => {
  await assertSucceeds(ask(env.authenticatedContext('alice').firestore(), 'alice', 'bob'));
  const alice = env.authenticatedContext('alice').firestore();
  const bob = env.authenticatedContext('bob').firestore();
  await assertFails(updateDoc(connRef(alice), { status: 'accepted', updatedAt: serverTimestamp() })); // requester
  await assertFails(updateDoc(connRef(env.authenticatedContext('eve').firestore()), { status: 'accepted', updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(connRef(bob), { status: 'accepted', requesterId: 'bob', updatedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(connRef(bob), { status: 'accepted', updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(connRef(bob), { status: 'pending', updatedAt: serverTimestamp() })); // no going back
});

test('the same pair cannot be created twice by the other side', async () => {
  await assertSucceeds(ask(env.authenticatedContext('alice').firestore(), 'alice', 'bob'));
  await assertFails(ask(env.authenticatedContext('bob').firestore(), 'bob', 'alice'));
});

test('either member can delete a connection, outsiders cannot', async () => {
  await assertSucceeds(ask(env.authenticatedContext('alice').firestore(), 'alice', 'bob'));
  await assertFails(deleteDoc(connRef(env.authenticatedContext('eve').firestore())));
  await assertSucceeds(deleteDoc(connRef(env.authenticatedContext('bob').firestore())));
});

// ---- HUSS events ----
async function connectPair() {
  await ask(env.authenticatedContext('alice').firestore(), 'alice', 'bob');
  await updateDoc(connRef(env.authenticatedContext('bob').firestore()), { status: 'accepted', updatedAt: serverTimestamp() });
}
const today = () => Math.floor(Date.now() / 86400000);
const sendHuss = async (db, from, to, id = 'e' + Math.random().toString(36).slice(2)) => {
  const q = await getDoc(doc(db, 'hussQuota', from)).catch(() => null);
  const count = q && q.exists() && q.data().day === today() ? q.data().count + 1 : 1;
  const b = writeBatch(db);
  b.set(doc(db, 'huss', id), { from, to, createdAt: serverTimestamp() });
  b.set(doc(db, 'hussCooldowns', `${from}_${to}`), { lastAt: serverTimestamp() });
  b.set(doc(db, 'hussQuota', from), { day: today(), count });
  return b.commit();
};

test('a connected user can send a HUSS; only the two people can read it', async () => {
  await connectPair();
  const alice = env.authenticatedContext('alice').firestore();
  await assertSucceeds(sendHuss(alice, 'alice', 'bob', 'one'));
  await assertSucceeds(getDoc(doc(env.authenticatedContext('bob').firestore(), 'huss', 'one')));
  await assertFails(getDoc(doc(env.authenticatedContext('eve').firestore(), 'huss', 'one')));
});

test('no HUSS to someone you are not connected to, or while only pending', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  await assertFails(sendHuss(alice, 'alice', 'bob'));           // no connection at all
  await ask(alice, 'alice', 'bob');
  await assertFails(sendHuss(alice, 'alice', 'bob'));           // pending only
});

test('cannot forge the sender, skip the cooldown marker, or edit and delete events', async () => {
  await connectPair();
  const alice = env.authenticatedContext('alice').firestore();
  await assertFails(sendHuss(alice, 'bob', 'alice'));           // sending as bob
  await assertFails(setDoc(doc(alice, 'huss', 'nomarker'), { from: 'alice', to: 'bob', createdAt: serverTimestamp() }));
  await assertSucceeds(sendHuss(alice, 'alice', 'bob', 'ok'));
  await assertFails(updateDoc(doc(alice, 'huss', 'ok'), { to: 'eve' }));
  await assertFails(deleteDoc(doc(alice, 'huss', 'ok')));
  await assertFails(sendHuss(alice, 'alice', 'bob', 'ok'));     // same id twice
});

test('the 10 second cooldown is enforced by the database', async () => {
  await connectPair();
  const alice = env.authenticatedContext('alice').firestore();
  await assertSucceeds(sendHuss(alice, 'alice', 'bob'));
  await assertFails(sendHuss(alice, 'alice', 'bob'));           // immediately again
  // Bob to Alice is a separate cooldown.
  await assertSucceeds(sendHuss(env.authenticatedContext('bob').firestore(), 'bob', 'alice'));
});

test('a cooldown marker may name its HUSS, and then it counts for that one only', async () => {
  await connectPair();
  const alice = env.authenticatedContext('alice').firestore();
  // [ids] sent in one go, with a marker that names [names].
  const send = (ids, names, count = 1, to = 'bob') => {
    const b = writeBatch(alice);
    for (const id of ids) b.set(doc(alice, 'huss', id), { from: 'alice', to, createdAt: serverTimestamp() });
    b.set(doc(alice, 'hussCooldowns', `alice_${to}`), { lastAt: serverTimestamp(), hussId: names });
    b.set(doc(alice, 'hussQuota', 'alice'), { day: today(), count });
    return b.commit();
  };
  await assertFails(send(['one', 'two'], 'one'));
  await assertFails(send(['one'], 'other'));
  await assertFails(send(['one'], ''));
  await assertFails(send(['one'], 7));
  await assertSucceeds(send(['one'], 'one'));
  await assertFails(send(['two'], 'two', 2)); // still ten seconds

  // A marker on its own cannot point at an old one, nor at a HUSS to another.
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'hussCooldowns', 'alice_bob'), { lastAt: new Date(Date.now() - 60000), hussId: 'one' });
    await setDoc(doc(ctx.firestore(), 'connections', 'alice_carl'), { members: ['alice', 'carl'], requesterId: 'alice', status: 'accepted', createdAt: new Date(), updatedAt: new Date() });
  });
  const mark = (who, over = {}) => setDoc(doc(alice, 'hussCooldowns', `alice_${who}`), { lastAt: serverTimestamp(), ...over });
  await assertFails(mark('bob', { hussId: 'one' }));
  await assertFails(mark('carl', { hussId: 'one' }));
  await assertFails(mark('bob', { junk: 1 }));

  // An app that does not name it can follow one that does.
  await assertSucceeds(sendHuss(alice, 'alice', 'bob', 'three'));
});

test('the cooldown marker cannot be read or written for someone else', async () => {
  await connectPair();
  const eve = env.authenticatedContext('eve').firestore();
  await assertFails(setDoc(doc(eve, 'hussCooldowns', 'alice_bob'), { lastAt: serverTimestamp() }));
  await assertFails(getDoc(doc(env.authenticatedContext('alice').firestore(), 'hussCooldowns', 'alice_bob')));
});

test('events can be listed only through a query on my own uid', async () => {
  await connectPair();
  await assertSucceeds(sendHuss(env.authenticatedContext('alice').firestore(), 'alice', 'bob'));
  const bob = env.authenticatedContext('bob').firestore();
  assert.equal((await assertSucceeds(getDocs(query(collection(bob, 'huss'), where('to', '==', 'bob'))))).size, 1);
  await assertFails(getDocs(query(collection(env.authenticatedContext('eve').firestore(), 'huss'), where('to', '==', 'bob'))));
  await assertFails(getDocs(collection(bob, 'huss')));
});

test('checking whether a link exists works, but an existing link stays private', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  await assertSucceeds(getDoc(connRef(alice))); // does not exist yet
  await assertSucceeds(ask(alice, 'alice', 'bob'));
  await assertFails(getDoc(connRef(env.authenticatedContext('eve').firestore())));
  await assertSucceeds(getDoc(connRef(env.authenticatedContext('bob').firestore())));
});

test('device tokens: owner can register and remove, nobody can read them back', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  const ref = (db, uid) => doc(db, 'userDevices', uid, 'tokens', 'tok123');
  const data = { token: 'tok123', platform: 'android', updatedAt: serverTimestamp() };
  await assertSucceeds(setDoc(ref(alice, 'alice'), data));
  await assertFails(getDoc(ref(alice, 'alice')));
  await assertFails(setDoc(ref(env.authenticatedContext('eve').firestore(), 'alice'), data));
  await assertFails(setDoc(doc(alice, 'userDevices', 'alice', 'tokens', 'other'), data)); // id must equal token
  await assertFails(setDoc(ref(alice, 'alice'), { ...data, extra: 1 }));
  await assertSucceeds(deleteDoc(ref(alice, 'alice')));
});

// ---- blocks ----
const block = (db, blocker, blocked) =>
  setDoc(doc(db, 'blocks', `${blocker}_${blocked}`), { blocker, blocked, createdAt: serverTimestamp() });

test('blocks: only the blocker can create, read and remove them', async () => {
  const bob = env.authenticatedContext('bob').firestore();
  await assertSucceeds(block(bob, 'bob', 'alice'));
  await assertFails(block(env.authenticatedContext('eve').firestore(), 'bob', 'carol')); // not yours
  await assertFails(block(bob, 'bob', 'bob')); // not yourself
  await assertSucceeds(getDoc(doc(bob, 'blocks', 'bob_alice')));
  // The app looks for it before it asks somebody to connect.
  const mine = (who) => getDocs(query(collection(bob, 'blocks'), where('blocker', '==', 'bob'), where('blocked', '==', who), limit(1)));
  assert.equal((await assertSucceeds(mine('alice'))).size, 1);
  assert.equal((await assertSucceeds(mine('carol'))).size, 0);
  await assertFails(getDoc(doc(env.authenticatedContext('alice').firestore(), 'blocks', 'bob_alice'))); // blocked can't see
  await assertFails(deleteDoc(doc(env.authenticatedContext('alice').firestore(), 'blocks', 'bob_alice')));
  await assertSucceeds(deleteDoc(doc(bob, 'blocks', 'bob_alice')));
});

test('blocks: a blocked person cannot HUSS or send a request', async () => {
  await connectPair();
  const bob = env.authenticatedContext('bob').firestore();
  const alice = env.authenticatedContext('alice').firestore();
  await assertSucceeds(sendHuss(alice, 'alice', 'bob'));
  await assertSucceeds(block(bob, 'bob', 'alice'));
  await assertFails(sendHuss(alice, 'alice', 'bob')); // blocked, even before the link is removed
  await assertSucceeds(deleteDoc(connRef(bob)));
  await assertFails(ask(alice, 'alice', 'bob')); // cannot ask again
  await assertSucceeds(ask(env.authenticatedContext('carol').firestore(), 'carol', 'bob')); // others unaffected
  await assertSucceeds(deleteDoc(doc(bob, 'blocks', 'bob_alice')));
  await assertSucceeds(ask(alice, 'alice', 'bob')); // unblocked: allowed again
});

// ---- QR invites ----
const invite = (db, token, uid, minutes) =>
  setDoc(doc(db, 'invites', token), {
    uid, createdAt: serverTimestamp(), expiresAt: new Date(Date.now() + minutes * 60000),
  });
const TOKEN = 'AbCdEfGhJkLmNpQrStUvWxYz23';

test('invites: short-lived, readable by token only, owner can delete', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  const bob = env.authenticatedContext('bob').firestore();
  await assertSucceeds(invite(alice, TOKEN, 'alice', 10));
  await assertSucceeds(getDoc(doc(bob, 'invites', TOKEN)));
  await assertFails(getDocs(collection(bob, 'invites'))); // no listing
  await assertFails(invite(alice, 'AbCdEfGhJkLmNpQrStUvWxYz24', 'alice', 60)); // too long-lived
  await assertFails(invite(alice, 'AbCdEfGhJkLmNpQrStUvWxYz25', 'bob', 10)); // someone else's
  await assertFails(invite(alice, 'short', 'alice', 10)); // weak token
  await assertFails(deleteDoc(doc(bob, 'invites', TOKEN)));
  await assertSucceeds(deleteDoc(doc(alice, 'invites', TOKEN)));
});

test('invites: an expired token cannot be read', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'invites', TOKEN), { uid: 'alice', createdAt: new Date(), expiresAt: new Date(Date.now() - 1000) });
  });
  await assertFails(getDoc(doc(env.authenticatedContext('bob').firestore(), 'invites', TOKEN)));
});

// ---- reactions ----
const react = (db, from, to, hussId, emoji = 'fire') =>
  setDoc(doc(db, 'reactions', `${hussId}_${from}`), { from, to, hussId, emoji, createdAt: serverTimestamp() });

test('reactions: only the receiver of a HUSS reacts, once, with an allowed reaction', async () => {
  await connectPair();
  const alice = env.authenticatedContext('alice').firestore();
  const bob = env.authenticatedContext('bob').firestore();
  await sendHuss(alice, 'alice', 'bob', 'evt1');
  await assertSucceeds(react(bob, 'bob', 'alice', 'evt1'));
  await assertFails(react(bob, 'bob', 'alice', 'evt1', 'laugh')); // already reacted (no update)
  await assertFails(react(alice, 'alice', 'bob', 'evt1')); // the sender cannot react to their own HUSS
  await assertFails(react(env.authenticatedContext('eve').firestore(), 'eve', 'alice', 'evt1')); // stranger
  await assertFails(setDoc(doc(bob, 'reactions', 'evt1_bob'), { from: 'bob', to: 'alice', hussId: 'evt1', emoji: 'rude', createdAt: serverTimestamp() }));
  await assertSucceeds(getDoc(doc(alice, 'reactions', 'evt1_bob')));
  await assertFails(getDoc(doc(env.authenticatedContext('eve').firestore(), 'reactions', 'evt1_bob')));
});

// ---- notification settings ----
test('userSettings: owner only, validated', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  const good = { soundEnabled: true, vibrationEnabled: true, quietEnabled: true, quietStart: 1320, quietEnd: 420, tzOffset: 480, updatedAt: serverTimestamp() };
  await assertSucceeds(setDoc(doc(alice, 'userSettings', 'alice'), good));
  await assertFails(setDoc(doc(alice, 'userSettings', 'alice'), { ...good, quietStart: 5000 }));
  await assertFails(setDoc(doc(alice, 'userSettings', 'alice'), { ...good, extra: 1 }));
  await assertFails(getDoc(doc(env.authenticatedContext('eve').firestore(), 'userSettings', 'alice')));
  await assertFails(setDoc(doc(env.authenticatedContext('eve').firestore(), 'userSettings', 'alice'), good));
});

// ---- account deletion ----
test('a user can delete their own profile but nobody else can', async () => {
  const alice = env.authenticatedContext('alice').firestore();
  await assertSucceeds(register(alice, 'alice', 'alice_1', '482917'));
  await assertFails(deleteDoc(doc(env.authenticatedContext('eve').firestore(), 'users', 'alice')));
  await assertSucceeds(deleteDoc(doc(alice, 'users', 'alice')));
  await assertSucceeds(deleteDoc(doc(alice, 'usernames', 'alice_1')));
  await assertSucceeds(deleteDoc(doc(alice, 'userCodes', '482917')));
});

test('daily cap: the counter must rise by one with every HUSS and stops at 300', async () => {
  await connectPair();
  const alice = env.authenticatedContext('alice').firestore();
  await assertSucceeds(sendHuss(alice, 'alice', 'bob'));
  assert.equal((await getDoc(doc(alice, 'hussQuota', 'alice'))).data().count, 1);

  // A HUSS that does not touch the counter is refused.
  const noCount = writeBatch(alice);
  noCount.set(doc(alice, 'huss', 'sneaky1'), { from: 'alice', to: 'bob', createdAt: serverTimestamp() });
  noCount.set(doc(alice, 'hussCooldowns', 'alice_bob'), { lastAt: serverTimestamp() });
  await assertFails(noCount.commit());

  // Cannot rewind or jump the counter.
  await assertFails(setDoc(doc(alice, 'hussQuota', 'alice'), { day: today(), count: 1 }));
  await assertFails(setDoc(doc(alice, 'hussQuota', 'alice'), { day: today(), count: 50 }));
  await assertFails(setDoc(doc(env.authenticatedContext('eve').firestore(), 'hussQuota', 'alice'), { day: today(), count: 2 }));
  await assertFails(getDoc(doc(env.authenticatedContext('eve').firestore(), 'hussQuota', 'alice')));
});

test('daily cap: the 301st HUSS of the day is refused, a new day starts again', async () => {
  await connectPair();
  const alice = env.authenticatedContext('alice').firestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'hussQuota', 'alice'), { day: today(), count: 300 });
  });
  await assertFails(sendHuss(alice, 'alice', 'bob'));
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'hussQuota', 'alice'), { day: today() - 1, count: 300 });
  });
  await assertSucceeds(sendHuss(alice, 'alice', 'bob'));
  assert.equal((await getDoc(doc(alice, 'hussQuota', 'alice'))).data().count, 1);
});

// ---- presence ----
test('presence: only I write it, only accepted connections read it', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'connections', 'alice_bob'), { members: ['alice', 'bob'], requesterId: 'alice', status: 'accepted', createdAt: new Date(), updatedAt: new Date() });
    await setDoc(doc(ctx.firestore(), 'connections', 'alice_carl'), { members: ['alice', 'carl'], requesterId: 'alice', status: 'pending', createdAt: new Date(), updatedAt: new Date() });
  });
  const alice = env.authenticatedContext('alice').firestore();
  const ping = { online: true, hidden: false, lastSeen: serverTimestamp() };
  await assertSucceeds(setDoc(doc(alice, 'presence', 'alice'), ping));
  await assertSucceeds(getDoc(doc(alice, 'presence', 'alice')));
  // A connected friend can read it; a pending or unknown person cannot.
  await assertSucceeds(getDoc(doc(env.authenticatedContext('bob').firestore(), 'presence', 'alice')));
  await assertFails(getDoc(doc(env.authenticatedContext('carl').firestore(), 'presence', 'alice')));
  await assertFails(getDoc(doc(env.authenticatedContext('mallory').firestore(), 'presence', 'alice')));
  await assertFails(getDocs(collection(env.authenticatedContext('bob').firestore(), 'presence')));
  // Nobody writes for someone else, with extra fields, or with a fake time.
  await assertFails(setDoc(doc(env.authenticatedContext('bob').firestore(), 'presence', 'alice'), ping));
  await assertFails(setDoc(doc(alice, 'presence', 'alice'), { ...ping, extra: 1 }));
  await assertFails(setDoc(doc(alice, 'presence', 'alice'), { ...ping, lastSeen: new Date(0) }));
  await assertFails(setDoc(doc(alice, 'presence', 'alice'), { ...ping, online: 'yes' }));
});

test('spaces: only the two accepted partners use the shared space, dates and photos', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'connections', 'alice_bob'), { members: ['alice', 'bob'], requesterId: 'alice', status: 'accepted', createdAt: new Date(), updatedAt: new Date() });
    await setDoc(doc(ctx.firestore(), 'connections', 'alice_carl'), { members: ['alice', 'carl'], requesterId: 'alice', status: 'pending', createdAt: new Date(), updatedAt: new Date() });
  });
  const alice = env.authenticatedContext('alice').firestore();
  const bob = env.authenticatedContext('bob').firestore();
  const eve = env.authenticatedContext('eve').firestore();
  const space = { coins: 20, owned: ['plant'], placed: [], scores: {}, bestTeam: 0, updatedAt: serverTimestamp() };

  await assertSucceeds(setDoc(doc(alice, 'spaces', 'alice_bob'), space));
  await assertSucceeds(getDoc(doc(bob, 'spaces', 'alice_bob')));
  await assertFails(getDoc(doc(eve, 'spaces', 'alice_bob')));
  await assertFails(setDoc(doc(eve, 'spaces', 'alice_bob'), space));
  await assertFails(setDoc(doc(alice, 'spaces', 'alice_carl'), space)); // pending is not enough
  await assertFails(setDoc(doc(alice, 'spaces', 'alice_bob'), { ...space, coins: -1 }));
  await assertFails(setDoc(doc(alice, 'spaces', 'alice_bob'), { ...space, extra: 1 }));

  const day = doc(alice, 'spaces', 'alice_bob', 'dates', '2026-02-14');
  const date = { title: 'Picnic', place: 'Park', time: '7 PM', notes: '', mood: 3, createdBy: 'alice', createdAt: serverTimestamp(), updatedAt: serverTimestamp() };
  await assertSucceeds(setDoc(day, date));
  await assertFails(setDoc(doc(alice, 'spaces', 'alice_bob', 'dates', 'tomorrow'), date));
  await assertFails(setDoc(doc(bob, 'spaces', 'alice_bob', 'dates', '2026-02-15'), { ...date, createdBy: 'alice' }));
  await assertSucceeds(updateDoc(doc(bob, 'spaces', 'alice_bob', 'dates', '2026-02-14'), { title: 'Dinner', updatedAt: serverTimestamp() }));
  await assertFails(getDoc(doc(eve, 'spaces', 'alice_bob', 'dates', '2026-02-14')));

  const photos = (db) => collection(db, 'spaces', 'alice_bob', 'dates', '2026-02-14', 'photos');
  await assertSucceeds(addDoc(photos(bob), { by: 'bob', data: 'AAAA', createdAt: serverTimestamp() }));
  await assertFails(addDoc(photos(bob), { by: 'alice', data: 'AAAA', createdAt: serverTimestamp() }));
  await assertFails(addDoc(photos(bob), { by: 'bob', data: 'A'.repeat(700000), createdAt: serverTimestamp() }));
  await assertFails(addDoc(photos(eve), { by: 'eve', data: 'AAAA', createdAt: serverTimestamp() }));
  await assertSucceeds(getDocs(photos(alice)));
});

test('sync tap lobby: only the two partners, only the sync doc, only valid fields', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'connections', 'alice_bob'), { members: ['alice', 'bob'], requesterId: 'alice', status: 'accepted', createdAt: new Date(), updatedAt: new Date() });
  });
  const alice = env.authenticatedContext('alice').firestore();
  const eve = env.authenticatedContext('eve').firestore();
  const live = (db, id = 'sync') => doc(db, 'spaces', 'alice_bob', 'live', id);
  await assertSucceeds(setDoc(live(alice), { ready: { alice: 1 }, updatedAt: serverTimestamp() }, { merge: true }));
  await assertSucceeds(setDoc(live(alice), { round: 1, ready: { alice: 1 }, updatedAt: serverTimestamp() }, { merge: true }));
  await assertSucceeds(getDoc(live(alice)));
  await assertFails(getDoc(live(eve)));
  await assertFails(setDoc(live(eve), { ready: { eve: 1 }, updatedAt: serverTimestamp() }));
  await assertFails(setDoc(live(alice, 'other'), { ready: {}, updatedAt: serverTimestamp() }));
  await assertFails(setDoc(live(alice), { round: -1, updatedAt: serverTimestamp() }));
  await assertFails(setDoc(live(alice), { ready: {}, junk: 1, updatedAt: serverTimestamp() }));
});

test('streakRestores: only the two partners, at most 3 restored days', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'connections', 'alice_bob'), { members: ['alice', 'bob'], requesterId: 'alice', status: 'accepted', createdAt: new Date(), updatedAt: new Date() });
  });
  const alice = env.authenticatedContext('alice').firestore();
  const bob = env.authenticatedContext('bob').firestore();
  const eve = env.authenticatedContext('eve').firestore();
  const ref = (db) => doc(db, 'streakRestores', 'alice_bob');
  await assertSucceeds(setDoc(ref(alice), { days: [1, 2], updatedAt: serverTimestamp() }));
  await assertSucceeds(getDoc(ref(bob)));
  await assertFails(getDoc(ref(eve)));
  await assertFails(setDoc(ref(eve), { days: [1], updatedAt: serverTimestamp() }));
  await assertFails(setDoc(ref(bob), { days: [1, 2, 3, 4], updatedAt: serverTimestamp() }));
  await assertFails(setDoc(ref(bob), { days: [1], updatedAt: serverTimestamp(), extra: 1 }));
  // A used restore cannot be taken back to get a new one.
  await assertFails(setDoc(ref(bob), { days: [], updatedAt: serverTimestamp() }));
  await assertFails(setDoc(ref(bob), { days: [2, 3], updatedAt: serverTimestamp() }));
  await assertSucceeds(setDoc(ref(bob), { days: [1, 2, 3], updatedAt: serverTimestamp() }));
});

test('pairStreaks: partners only, forward only, no faster than the days', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'connections', 'alice_bob'), { members: ['alice', 'bob'], requesterId: 'alice', status: 'accepted', createdAt: new Date(), updatedAt: new Date() });
  });
  const alice = env.authenticatedContext('alice').firestore();
  const bob = env.authenticatedContext('bob').firestore();
  const eve = env.authenticatedContext('eve').firestore();
  const ref = (db) => doc(db, 'pairStreaks', 'alice_bob');
  const today = Math.floor(Date.now() / 86400000);
  const s = (over = {}) => ({ last: today - 2, run: 5, best: 9, total: 40, updatedAt: serverTimestamp(), ...over });
  await assertSucceeds(getDoc(ref(alice)));
  await assertFails(setDoc(ref(eve), s()));
  await assertFails(setDoc(ref(alice), s({ last: today + 1 })));
  await assertFails(setDoc(ref(alice), s({ best: 4 })));
  await assertSucceeds(setDoc(ref(alice), s()));
  await assertFails(getDoc(ref(eve)));
  await assertFails(setDoc(ref(bob), s({ last: today - 3 })));
  await assertFails(setDoc(ref(bob), s({ last: today - 1, run: 8, best: 9 })));
  await assertFails(setDoc(ref(bob), s({ last: today - 1, run: 6, best: 8 })));
  await assertSucceeds(setDoc(ref(bob), s({ last: today - 1, run: 6, total: 41 })));
});

test('coins: one write cannot fill the purse; town life is partner-only', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'connections', 'alice_bob'), { members: ['alice', 'bob'], requesterId: 'alice', status: 'accepted', createdAt: new Date(), updatedAt: new Date() });
  });
  const alice = env.authenticatedContext('alice').firestore();
  const eve = env.authenticatedContext('eve').firestore();
  const space = (coins) => ({ coins, owned: [], placed: [{ id: 'sofa', x: 0.5, y: 0.5, r: 0, room: 'den' }], scores: {}, bestTeam: 0, updatedAt: serverTimestamp() });
  const ref = doc(alice, 'spaces', 'alice_bob');
  await assertFails(setDoc(ref, space(5000)));
  await assertSucceeds(setDoc(ref, space(35)));
  await assertFails(setDoc(ref, space(96)));
  await assertSucceeds(setDoc(ref, space(95)));
  await assertSucceeds(setDoc(ref, space(0)));
  const life = (db) => doc(db, 'spaces', 'alice_bob', 'live', 'life');
  const data = { data: '{"bag":{"milk":1}}', v: 1, updatedAt: serverTimestamp() };
  await assertSucceeds(setDoc(life(alice), data));
  await assertFails(setDoc(life(eve), data));
  await assertFails(getDoc(life(eve)));
  // Who is in the world is for the two of them only.
  const where = (db) => doc(db, 'spaces', 'alice_bob', 'live', 'where');
  const here = { data: '{"alice":{"l":"mall","n":1}}', v: 1, updatedAt: serverTimestamp() };
  await assertSucceeds(setDoc(where(alice), here));
  await assertSucceeds(getDoc(where(env.authenticatedContext('bob').firestore())));
  await assertFails(setDoc(where(eve), here));
  await assertFails(getDoc(where(eve)));
});

test('daily answers stay hidden until both answered; countdowns are partner-only', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'connections', 'alice_bob'), { members: ['alice', 'bob'], requesterId: 'alice', status: 'accepted', createdAt: new Date(), updatedAt: new Date() });
  });
  const alice = env.authenticatedContext('alice').firestore();
  const bob = env.authenticatedContext('bob').firestore();
  const eve = env.authenticatedContext('eve').firestore();
  const d = (db, who) => doc(db, 'spaces', 'alice_bob', 'daily', `2026-12-17_${who}`);
  const ans = (who, answer = 'pizza') => ({ by: who, day: '2026-12-17', answer, createdAt: serverTimestamp() });
  await assertSucceeds(setDoc(d(alice, 'alice'), ans('alice')));
  await assertFails(getDoc(d(bob, 'alice')));
  await assertFails(setDoc(d(bob, 'alice'), ans('bob')));
  await assertFails(setDoc(d(bob, 'bob'), ans('bob', 'x'.repeat(281))));
  await assertSucceeds(setDoc(d(bob, 'bob'), ans('bob')));
  await assertSucceeds(getDoc(d(bob, 'alice')));
  await assertFails(getDoc(d(eve, 'alice')));
  await assertFails(setDoc(d(alice, 'alice'), ans('alice', 'changed')));

  const c = (db) => doc(db, 'spaces', 'alice_bob', 'countdowns', 'c1');
  const cd = (who, extra = {}) => ({ title: 'Anniversary', date: '2027-02-14', kind: 'anniversary', yearly: true, createdBy: who, updatedAt: serverTimestamp(), ...extra });
  await assertSucceeds(setDoc(c(alice), cd('alice')));
  await assertSucceeds(getDoc(c(bob)));
  await assertFails(getDoc(c(eve)));
  await assertFails(setDoc(c(alice), cd('alice', { kind: 'party' })));
  await assertFails(setDoc(c(alice), cd('alice', { title: '' })));
});

test('music for a film goes from one to the other, and nobody else', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'connections', 'alice_bob'), { members: ['alice', 'bob'], requesterId: 'alice', status: 'accepted', createdAt: new Date(), updatedAt: new Date() });
  });
  const alice = env.authenticatedContext('alice').firestore();
  const bob = env.authenticatedContext('bob').firestore();
  const eve = env.authenticatedContext('eve').firestore();
  const music = (db, film = 'moon') => doc(db, 'spaces', 'alice_bob', 'music', film);
  const part = (db, n) => doc(db, 'spaces', 'alice_bob', 'music', 'moon', 'parts', `${n}`);
  const note = (by, extra = {}) => ({ by, parts: 60, bytes: 53000000, sha: 'a'.repeat(64), state: 'sending', createdAt: serverTimestamp(), ...extra });
  const piece = (size) => ({ data: Bytes.fromUint8Array(new Uint8Array(size)) });

  // Pieces only after the announcement, and only from the one who made it.
  await assertFails(setDoc(part(alice, 0), piece(10)));
  await assertFails(setDoc(music(eve), note('eve')));
  await assertFails(setDoc(music(alice), note('bob')));
  await assertFails(setDoc(music(alice), note('alice', { parts: 61 })));
  await assertFails(setDoc(music(alice), note('alice', { parts: 2 })));
  await assertFails(setDoc(music(alice, 'other'), note('alice')));
  await assertSucceeds(setDoc(music(alice), note('alice')));
  await assertSucceeds(setDoc(part(alice, 0), piece(900000)));
  await assertFails(setDoc(part(alice, 1), piece(900001)));
  await assertFails(setDoc(part(alice, 60), piece(10)));
  await assertFails(setDoc(part(alice, 1), { data: 'text' }));
  await assertFails(setDoc(part(bob, 1), piece(10)));
  await assertFails(setDoc(part(eve, 1), piece(10)));
  for (let i = 1; i < 60; i++) await setDoc(part(alice, i), piece(10));

  // Not taken before it is ready, and not replaced by the other.
  await assertFails(updateDoc(music(bob), { state: 'got' }));
  await assertSucceeds(updateDoc(music(alice), { state: 'ready', createdAt: serverTimestamp() }));
  await assertFails(setDoc(music(bob), note('bob')));
  await assertFails(setDoc(part(alice, 1), piece(10)));
  await assertSucceeds(getDoc(music(bob)));
  await assertSucceeds(getDoc(part(bob, 0)));
  await assertFails(getDoc(music(eve)));
  await assertFails(getDoc(part(eve, 0)));
  await assertFails(deleteDoc(part(eve, 0)));

  // It arrived: the pieces go a few at a time (the server refuses more than
  // 10 MB in one step), then the word that they did.
  await assertFails(updateDoc(music(bob), { state: 'got', bytes: 5 }));
  await assertFails(deleteDoc(music(bob)));
  for (let from = 0; from < 60; from += 6) {
    await assertSucceeds(runTransaction(bob, async (tx) => {
      await tx.get(music(bob));
      for (let i = from; i < from + 6; i++) tx.delete(part(bob, i));
    }));
  }
  await assertSucceeds(runTransaction(bob, async (tx) => {
    await tx.get(music(bob));
    tx.update(music(bob), { state: 'got' });
  }));
  assert.equal((await getDoc(part(alice, 0))).exists(), false);
  // Then the other may send something, over it, and take it back.
  await assertSucceeds(runTransaction(bob, async (tx) => {
    await tx.get(music(bob));
    for (let i = 0; i < 60; i++) tx.delete(part(bob, i));
    tx.set(music(bob), note('bob'));
  }));
  await assertSucceeds(setDoc(part(bob, 0), piece(10)));
  await assertSucceeds(runTransaction(bob, async (tx) => {
    await tx.get(music(bob));
    for (let i = 0; i < 60; i++) tx.delete(part(bob, i));
    tx.delete(music(bob));
  }));
});
