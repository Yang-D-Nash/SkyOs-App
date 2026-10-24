"use strict";
const test = require('node:test');
const assert = require('node:assert/strict');
const {memoryFirestore} = require('./helpers/chat-memory-firestore');
const {createSupportRequestHandler} = require('../src/chat/support-request-handler');
const {pairID} = require('../src/chat/direct-chat-policy');
const {createDirectChatPurger} = require('../src/chat/direct-chat-cleanup');
class HttpsError extends Error { constructor(code, message) { super(message); this.code = code; } }
const clock = 1792872000000;
function fixture(enabled = true) {
  const db = memoryFirestore();
  const handler = createSupportRequestHandler({firestore: db, HttpsError,
    assertOwner: async auth => { if (auth?.token?.role !== 'owner') throw new HttpsError('permission-denied'); },
    loadSupportAccount: async uid => ({role: uid === 'agent' ? 'admin' : 'user', disabled: false}),
    getRuntimeConfig: async () => ({supportRequestsEnabled: enabled}),
    readAccountWriteLifecycle: async (tx, store, uid) => {
      const ref = store.collection('accountCommerceLifecycle').doc(uid);
      const row = await tx.get(ref);
      if (row.exists && row.data().status !== 'active') throw new HttpsError('failed-precondition');
      return ref;
    }, recordAccountWriteLifecycle: (tx, ref) => tx.set(ref, {status: 'active'}), now: () => clock});
  return {db, handler};
}
const request = (action, values = {}, uid = 'alice', role = 'user') => ({auth: {uid, token: {role}}, app: {}, data: {action, ...values}});
const draft = {id: 'stable1', title: 'Hilfe', body: 'Nur lokale Testdaten', liveRequested: true};
test('support is closed by default and requires authenticated App Check request', async () => {
  await assert.rejects(fixture(false).handler(request('create', draft)), error => error.code === 'unavailable');
  await assert.rejects(fixture().handler({...request('create', draft), auth: null}), error => error.code === 'unauthenticated');
  await assert.rejects(fixture().handler({...request('create', draft), app: null}), error => error.code === 'failed-precondition');
});
test('repeated creation is idempotent and request does not claim live connection', async () => {
  const {db, handler} = fixture();
  const first = await handler(request('create', draft));
  const retry = await handler(request('create', draft));
  assert.deepEqual(first, retry); assert.equal(first.status, 'requested');
  assert.equal(db.data.get('supportRequestOperations/capacity').created, 1);
  await assert.rejects(handler(request('create', {...draft, body: 'Anderer Inhalt'})), error => error.code === 'already-exists');
});
test('user cannot inspect global queue, other tickets or assign support', async () => {
  const {handler} = fixture();
  const receipt = await handler(request('create', draft));
  await assert.rejects(handler(request('queue')), error => error.code === 'permission-denied');
  await assert.rejects(handler(request('assign', {id: receipt.id, revision: 0, targetUid: 'agent'})), error => error.code === 'permission-denied');
  await assert.rejects(handler(request('close', {id: receipt.id, revision: 0}, 'eve')), error => error.code === 'permission-denied');
  assert.equal((await handler(request('listMine', {}, 'eve'))).items.length, 0);
});
test('owner assigns only verified staff; only assigned staff can take over', async () => {
  const {db, handler} = fixture();
  const receipt = await handler(request('create', draft));
  await assert.rejects(handler(request('assign', {id: receipt.id, revision: 0, targetUid: 'user'}, 'owner', 'owner')), error => error.code === 'failed-precondition');
  await handler(request('assign', {id: receipt.id, revision: 0, targetUid: 'agent'}, 'owner', 'owner'));
  await assert.rejects(handler(request('take', {id: receipt.id, revision: 1}, 'other', 'admin')), error => error.code === 'permission-denied');
  await handler(request('take', {id: receipt.id, revision: 1}, 'agent', 'admin'));
  assert.equal(db.data.get(`supportRequests/${receipt.id}`).status, 'in_progress');
  await assert.rejects(handler(request('close', {id: receipt.id, revision: 0})), error => error.code === 'aborted');
});
test('personal creation cap rejects fourth new ticket, not a retry', async () => {
  const {handler} = fixture();
  for (let n = 0; n < 3; n++) await handler(request('create', {...draft, id: `item${n}`}));
  await assert.rejects(handler(request('create', {...draft, id: 'fourth'})), error => error.code === 'resource-exhausted');
  await handler(request('create', {...draft, id: 'item0'}));
});
test('deletion barrier blocks requests without creating ticket', async () => {
  const {db, handler} = fixture();
  db.data.set('accountCommerceLifecycle/alice', {status: 'deleting'});
  await assert.rejects(handler(request('create', draft)), error => error.code === 'failed-precondition');
  assert.equal(db.data.has(`supportRequests/${pairID('alice', draft.id)}`), false);
});
test('account cleanup deletes own support requests and releases assigned work', async () => {
  const {db} = fixture();
  db.data.set('accountCommerceLifecycle/alice', {status: 'deleting', operationId: 'local'});
  db.data.set('supportRequests/own', {requester: 'alice', status: 'requested', revision: 0});
  for (let n = 0; n < 105; n++) db.data.set(`supportRequests/own/messages/m${n}`, {text: 'Local only'});
  db.data.set('supportRequests/assigned', {requester: 'other', assignedTo: 'alice', status: 'in_progress', revision: 2});
  db.data.set('supportRequestLimits/alice', {actions: 1});
  await createDirectChatPurger({firestore: db, HttpsError, now: () => clock})({uid: 'alice', operationId: 'local'});
  assert.equal(db.data.has('supportRequests/own'), false);
  assert.equal([...db.data.keys()].some(key => key.startsWith('supportRequests/own/messages/')), false);
  assert.equal(db.data.get('supportRequests/assigned').assignedTo, null);
  assert.equal(db.data.get('supportRequests/assigned').status, 'requested');
  assert.equal(db.data.has('supportRequestLimits/alice'), false);
});
test('support messages require takeover, participants and current assignment', async () => {
  const {db, handler} = fixture();
  const {id} = await handler(request('create', draft));
  const send = {id, messageID: 'm1', text: 'Only local'};
  await assert.rejects(handler(request('send', send)), error => error.code === 'failed-precondition');
  await handler(request('assign', {id, revision: 0, targetUid: 'agent'}, 'owner', 'owner'));
  await assert.rejects(handler(request('messages', {id}, 'owner', 'owner')), error => error.code === 'permission-denied');
  await handler(request('take', {id, revision: 1}, 'agent', 'admin'));
  await handler(request('send', send));
  await handler(request('send', send));
  assert.equal(db.data.get(`supportRequests/${id}`).sequence, 1);
  assert.equal(db.data.get('supportRequestOperations/messageCapacity').sentCount, 1);
  assert.equal((await handler(request('messages', {id}, 'agent', 'admin'))).items.length, 1);
  db.data.set(`supportRequests/${id}`, {...db.data.get(`supportRequests/${id}`), assignedTo: 'new-agent', status: 'assigned'});
  await assert.rejects(handler(request('messages', {id}, 'agent', 'admin')), error => error.code === 'permission-denied');
  await assert.rejects(handler(request('send', {...send, messageID: 'm2'}, 'agent', 'admin')), error => error.code === 'permission-denied');
});
test('closed support request keeps authorized history but rejects writes', async () => {
  const {db, handler} = fixture();
  const {id} = await handler(request('create', draft));
  db.data.set(`supportRequests/${id}`, {...db.data.get(`supportRequests/${id}`), status: 'closed', assignedTo: 'agent'});
  const page = await handler(request('messages', {id}));
  assert.equal(page.canSend, false);
  await assert.rejects(handler(request('send', {id, messageID: 'm1', text: 'local'})), error => error.code === 'failed-precondition');
});
