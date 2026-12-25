import { test, before, after, beforeEach } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc, updateDoc, deleteDoc, getDocs, collection, collectionGroup, query, where, orderBy, limit } from 'firebase/firestore';

// The admin site (huss-admin) may list profiles and shared online status, and nothing else.
let env;
before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-huss-admin',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});
after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const now = new Date();
    await Promise.all([
      setDoc(doc(db, 'admins', 'boss'), {}),
      setDoc(doc(db, 'users', 'alice'), { uid: 'alice', username: 'alice_1', createdAt: now }),
      setDoc(doc(db, 'presence', 'alice'), { online: true, hidden: false, lastSeen: now }),
      setDoc(doc(db, 'presence', 'bob'), { online: false, hidden: true, lastSeen: now }),
      setDoc(doc(db, 'locations', 'alice'), { lat: 1, lng: 1, updatedAt: now }),
      setDoc(doc(db, 'huss', 'h1'), { from: 'alice', to: 'bob', createdAt: now, note: 'hi' }),
      setDoc(doc(db, 'connections', 'alice_bob'), { members: ['alice', 'bob'], status: 'accepted' }),
      setDoc(doc(db, 'spaces', 'alice_bob'), { coins: 1 }),
      setDoc(doc(db, 'userSettings', 'alice'), {}),
      setDoc(doc(db, 'blocks', 'alice_carl'), { blocker: 'alice', blocked: 'carl' }),
      setDoc(doc(db, 'userDevices', 'alice', 'tokens', 't1'), { token: 't1' }),
    ]);
  });
});

const as = (uid) => env.authenticatedContext(uid).firestore();
const profiles = (db) => getDocs(query(collection(db, 'users'), orderBy('createdAt', 'desc'), limit(1000)));
const shared = (db) => getDocs(query(collection(db, 'presence'), where('hidden', '==', false), limit(1000)));

test('an admin can list profiles and the online status people share', async () => {
  await assertSucceeds(profiles(as('boss')));
  await assertSucceeds(shared(as('boss')));
});

test('everyone else still cannot list anyone', async () => {
  for (const db of [as('alice'), env.unauthenticatedContext().firestore()]) {
    await assertFails(profiles(db));
    await assertFails(shared(db));
  }
});

test('an admin cannot see the status of people who hide it', async () => {
  await assertFails(getDocs(collection(as('boss'), 'presence')));
  await assertFails(getDocs(query(collection(as('boss'), 'presence'), where('hidden', '==', true))));
  await assertFails(getDoc(doc(as('boss'), 'presence', 'bob')));
});

test('an admin cannot read what people send, share or set', async () => {
  const db = as('boss');
  for (const name of ['huss', 'connections', 'locations', 'spaces', 'userSettings', 'blocks', 'reactions', 'invites', 'usernames', 'userCodes']) {
    await assertFails(getDocs(collection(db, name)));
  }
  await assertFails(getDoc(doc(db, 'huss', 'h1')));
  await assertFails(getDoc(doc(db, 'locations', 'alice')));
  await assertFails(getDoc(doc(db, 'spaces', 'alice_bob')));
  await assertFails(getDocs(collectionGroup(db, 'tokens')));
  await assertFails(getDocs(collectionGroup(db, 'photos')));
});

test('an admin cannot change or delete a person', async () => {
  const user = doc(as('boss'), 'users', 'alice');
  await assertFails(updateDoc(user, { displayName: 'x' }));
  await assertFails(deleteDoc(user));
  await assertFails(deleteDoc(doc(as('boss'), 'presence', 'alice')));
});

test('nobody can make themselves an admin or see who is one', async () => {
  await assertFails(setDoc(doc(as('alice'), 'admins', 'alice'), {}));
  await assertFails(setDoc(doc(as('boss'), 'admins', 'alice'), {}));
  await assertFails(deleteDoc(doc(as('boss'), 'admins', 'boss')));
  await assertFails(getDoc(doc(as('alice'), 'admins', 'boss')));
  await assertFails(getDocs(collection(as('boss'), 'admins')));
  await assertSucceeds(getDoc(doc(as('alice'), 'admins', 'alice')));
});
