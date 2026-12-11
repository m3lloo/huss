import { test, before, after, beforeEach } from 'node:test';
import { readFileSync } from 'node:fs';
import { initializeTestEnvironment, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, runTransaction, serverTimestamp } from 'firebase/firestore';

let env;
before(async () => { env = await initializeTestEnvironment({ projectId: 'demo-huss', firestore: { rules: readFileSync('../firestore.rules', 'utf8') } }); });
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

test('profile creation as a transaction (what the app does) is allowed', async () => {
  const db = env.authenticatedContext('alice').firestore();
  await assertSucceeds(runTransaction(db, async (tx) => {
    await tx.get(doc(db, 'usernames', 'alice_1'));
    await tx.get(doc(db, 'userCodes', '482917'));
    const s = serverTimestamp();
    tx.set(doc(db, 'usernames', 'alice_1'), { uid: 'alice', createdAt: s });
    tx.set(doc(db, 'userCodes', '482917'), { uid: 'alice', createdAt: s });
    tx.set(doc(db, 'users', 'alice'), { uid: 'alice', username: 'alice_1', displayName: 'A', status: '', hussCode: '482917',
      avatar: { skin: 0, hair: 0, hairColor: 0, shirt: 0, pants: 0, accessory: 0 }, isActive: true, createdAt: s, updatedAt: s });
  }));
});

test('connection request as a transaction (what the app does) is allowed', async () => {
  const db = env.authenticatedContext('alice').firestore();
  await assertSucceeds(runTransaction(db, async (tx) => {
    const ref = doc(db, 'connections', 'alice_bob');
    await tx.get(ref);
    tx.set(ref, { members: ['alice', 'bob'], requesterId: 'alice', status: 'pending', createdAt: serverTimestamp(), updatedAt: serverTimestamp() });
  }));
});
