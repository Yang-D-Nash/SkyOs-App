"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const admin = require("firebase-admin");
const {initializeTestEnvironment, assertFails, assertSucceeds} = require("@firebase/rules-unit-testing");
const {doc, getDoc, setDoc, deleteDoc, collection, query, limit, orderBy, getDocs, onSnapshot} = require("firebase/firestore");
const {HttpsError} = require("firebase-functions/v2/https");
const {createDirectChatHandler} = require("../src/chat/direct-chat-handler");
const {createDirectChatPurger} = require("../src/chat/direct-chat-cleanup");
const {readAccountWriteLifecycle, recordAccountWriteLifecycle} = require("../src/security/account-commerce-lifecycle");
const {pairID} = require("../src/chat/direct-chat-policy");
const {createChatOperationsHandler} = require("../src/chat/direct-chat-operations");
const {createSupportRequestHandler} = require("../src/chat/support-request-handler");
const projectId = "demo-skydown-chat";
let db, environment, app;
const id = pairID("alice", "bob");
const clock = 1792872000000;
const config = {directChatEnabled: true, directChatModerationReady: true, directChatDeletionReady: true,
  directChatCostPolicy: {dailyActions: 100, dailySendAttempts: 50, perUserDailyActions: 30, perUserDailySendAttempts: 20}};
const request = (action, fields = {}, uid = "alice") => ({auth: {uid, token: {}}, app: {appId: "emulator"},
  data: {action, chatID: id, ...fields}});
const handler = settings => createDirectChatHandler({firestore: db, HttpsError,
  getRuntimeConfig: async () => settings || config, readAccountWriteLifecycle, recordAccountWriteLifecycle, now: () => clock});

test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(127\.0\.0\.1|localhost):\d+$/,
    "Refuse nonlocal or missing emulator; never use production");
  environment = await initializeTestEnvironment({projectId,
    firestore: {rules: fs.readFileSync(process.env.CHAT_REALTIME_RULES_FILE || path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
  app = admin.initializeApp({projectId}, "chat-local-tests");
  db = app.firestore();
});
test.beforeEach(async () => {
  await environment.clearFirestore();
  const batch = db.batch();
  for (const uid of ["alice", "bob"]) {
    batch.set(db.doc(`directChatAccounts/${uid}`), {handle: `${uid}_22`, name: uid});
    batch.set(db.doc(`directChatInboxes/${uid}/items/${id}`), {status: "active", updatedAt: clock});
  }
  batch.set(db.doc(`directChats/${id}`), {members: ["alice", "bob"], status: "active", sequence: 0, requestedBy: "alice"});
  await batch.commit();
});
test.after(async () => {
  if (environment) await environment.cleanup();
  if (app) await app.delete();
});

test("parallel duplicate sends create exactly one stored message", async () => {
  const send = handler();
  await Promise.all([send(request("send", {messageID: "retry1", text: "Only local"})),
    send(request("send", {messageID: "retry1", text: "Only local"}))]);
  assert.equal((await db.collection(`directChats/${id}/messages`).get()).size, 1);
  assert.equal((await db.doc(`directChats/${id}`).get()).data().sequence, 1);
});
test("parallel admission cannot consume final global slot twice", async () => {
  const day = Math.floor(clock / 86400000);
  await db.doc('directChatOperations/dailyCapacity').set({day, actions: 99, sendAttempts: 0});
  const read = handler();
  const outcomes = await Promise.allSettled([read(request("profile")), read(request("profile", {}, "bob"))]);
  assert.equal(outcomes.filter(row => row.status === "fulfilled").length, 1);
  assert.equal((await db.doc('directChatOperations/dailyCapacity').get()).data().actions, 100);
});
test("block/send race leaves blocked chat and rejects subsequent sends", async () => {
  const call = handler();
  await Promise.allSettled([call(request("block")), call(request("send", {messageID: "race", text: "Only local"}, "bob"))]);
  assert.equal((await db.doc(`directChats/${id}`).get()).data().status, "blocked");
  await assert.rejects(call(request("send", {messageID: "after", text: "Only local"})),
    error => error.code === "failed-precondition");
});
test("deleting peer prevents messages; purge removes shared history and inboxes", async () => {
  await db.doc(`directChats/${id}/messages/old`).set({text: "Only local", sequence: 1, sender: "alice"});
  await db.doc('accountCommerceLifecycle/bob').set({status: "deleting", operationId: "local-delete"});
  await assert.rejects(handler()(request("send", {messageID: "during", text: "Only local"})),
    error => error.code === "failed-precondition");
  const purge = createDirectChatPurger({firestore: db, HttpsError});
  await purge({uid: "bob", operationId: "local-delete"});
  assert.equal((await db.doc(`directChats/${id}`).get()).exists, false);
  assert.equal((await db.collection(`directChats/${id}/messages`).get()).size, 0);
  assert.equal((await db.doc(`directChatInboxes/alice/items/${id}`).get()).exists, false);
});
test("Firestore rules deny private chat and quota data to user and owner clients", async () => {
  for (const role of ["user", "owner"]) {
    const client = environment.authenticatedContext(role === "user" ? "alice" : "owner", {role}).firestore();
    for (const key of [`directChats/${id}`, `directChats/${id}/messages/private`,
      `directChatInboxes/alice/items/${id}`, 'directChatLimits/alice',
      'directChatOperations/dailyCapacity', 'directChatReports/private', 'directChatOperationAudit/private',
      'supportRequests/private', 'supportRequests/private/messages/private', 'supportRequestLimits/alice']) {
      await assertFails(getDoc(doc(client, key)));
      await assertFails(setDoc(doc(client, key), {bypass: true}));
      await assertFails(deleteDoc(doc(client, key)));
    }
  }
});

async function realtimeFixture(uid = 'alice') {
  await db.doc('system/runtimeConfig').set({directChatRealtimeEnabled:true, directChatEnabled:true,
    directChatModerationReady:true, directChatDeletionReady:true});
  await db.doc(`directChats/${id}/messages/live1`).set({text:'Local fixture', sender:'alice', sequence:1, sentAt:clock});
  return environment.authenticatedContext(uid, {firebase:{sign_in_provider:'password'}}).firestore();
}
test('realtime permits own bounded inbox and active member messages, denies writes and unbounded queries', async()=>{
  const client = await realtimeFixture();
  await assertSucceeds(getDocs(query(collection(client, 'directChatInboxes/alice/items'), limit(30))));
  await assertSucceeds(getDocs(query(collection(client, `directChats/${id}/messages`), orderBy('sequence','desc'), limit(40))));
  await assertSucceeds(getDoc(doc(client, `directChats/${id}/messages/live1`)));
  for (const path of ['directChatInboxes/alice/items', `directChats/${id}/messages`]) {
    await assertFails(getDocs(collection(client, path)));
    await assertFails(getDocs(query(collection(client, path), limit(41))));
    await assertFails(setDoc(doc(client, path+'/bypass'), {text:'forged'}));
  }
  await assertFails(getDoc(doc(client, `directChats/${id}`)));
  await assertFails(getDoc(doc(client, 'directChatInboxes/bob/items/'+id)));
  await assertFails(deleteDoc(doc(client, `directChats/${id}/messages/live1`)));
});
test('realtime denies strangers and owner privilege escalation', async()=>{
  for (const uid of ['eve','owner']) {
    const client = await realtimeFixture(uid);
    await assertFails(getDocs(query(collection(client, `directChats/${id}/messages`), limit(40))));
    await assertFails(getDocs(query(collection(client, 'directChatInboxes/alice/items'), limit(30))));
  }
});
test('realtime gates fail closed and anonymous accounts cannot subscribe', async()=>{
  const client = await realtimeFixture();
  for (const field of ['directChatRealtimeEnabled','directChatEnabled','directChatModerationReady','directChatDeletionReady']) {
    await db.doc('system/runtimeConfig').update({[field]:false});
    await assertFails(getDocs(query(collection(client, `directChats/${id}/messages`), limit(40))));
    await db.doc('system/runtimeConfig').update({[field]:true});
  }
  const anonymous = environment.authenticatedContext('alice',{firebase:{sign_in_provider:'anonymous'}}).firestore();
  await assertFails(getDocs(query(collection(anonymous, `directChats/${id}/messages`), limit(40))));
  await db.doc('system/runtimeConfig').update({lockdown:true});
  await assertFails(getDocs(query(collection(client, 'directChatInboxes/alice/items'), limit(30))));
});
test('realtime denies blocked or pending conversations and either disabled/deleting participant', async()=>{
  const client = await realtimeFixture();
  for (const status of ['pending','blocked']) {
    await db.doc(`directChats/${id}`).update({status});
    await assertFails(getDocs(query(collection(client, `directChats/${id}/messages`), limit(40))));
  }
  await db.doc(`directChats/${id}`).update({status:'active'});
  for (const uid of ['alice','bob']) {
    await db.doc(`directChatAccounts/${uid}`).update({disabled:true});
    await assertFails(getDocs(query(collection(client, `directChats/${id}/messages`), limit(40))));
    await db.doc(`directChatAccounts/${uid}`).update({disabled:false});
    await db.doc(`accountCommerceLifecycle/${uid}`).set({status:'deleting'});
    await assertFails(getDocs(query(collection(client, `directChats/${id}/messages`), limit(40))));
    await db.doc(`accountCommerceLifecycle/${uid}`).delete();
  }
});
test('two signed-in participants receive a new callable message through realtime without polling', async()=>{
  const alice = await realtimeFixture('alice');
  const bob = environment.authenticatedContext('bob',{firebase:{sign_in_provider:'password'}}).firestore();
  const stops = [];
  const timers = [];
  const received = client => new Promise((resolve,reject)=>{
    timers.push(setTimeout(()=>reject(Error('Realtime delivery timed out')),8000));
    stops.push(onSnapshot(query(collection(client, `directChats/${id}/messages`), orderBy('sequence','desc'), limit(40)),
      snapshot=>{if(!snapshot.metadata.fromCache && snapshot.docs.some(row=>row.id==='alice_live-delivery'))resolve();},reject));
  });
  try {
    const deliveries = [received(alice),received(bob)];
    // Fixture sequence=1; advance parent before using the real send handler.
    await db.doc(`directChats/${id}`).update({sequence:1});
    await handler()(request('send',{messageID:'live-delivery',text:'Local realtime only'}));
    await Promise.all(deliveries);
  } finally { stops.forEach(stop=>stop()); timers.forEach(clearTimeout); }
});
test('active realtime listener cannot deliver new messages after contact is blocked', async()=>{
  const client = await realtimeFixture();
  let initialResolve, errorResolve, timer;
  const initial = new Promise(resolve=>{initialResolve=resolve;});
  const revoked = new Promise(resolve=>{errorResolve=resolve;});
  const stop = onSnapshot(query(collection(client, `directChats/${id}/messages`), limit(40)),
    snapshot=>{if(!snapshot.metadata.fromCache)initialResolve();}, error=>errorResolve(error));
  const timeout = new Promise((_,reject)=>{timer=setTimeout(()=>reject(new Error('Listener revocation timed out')),8000);});
  try {
    await Promise.race([initial,timeout]);
    await db.doc(`directChats/${id}`).update({status:'blocked'});
    await assertFails(getDoc(doc(client, `directChats/${id}/messages/live1`)));
    // A dependency-only update is not an immediate listener revocation signal in
    // this emulator. Force a subsequent message event and prove it is denied.
    // The app separately observes inbox status and cancels its message subscription.
    await db.doc(`directChats/${id}/messages/after-block`).set({text:'Must not deliver', sender:'bob', sequence:2, sentAt:clock+1});
    const error = await Promise.race([revoked,timeout]);
    assert.equal(error.code,'permission-denied');
  } finally { clearTimeout(timer); stop(); }
});

test("support parallel retries store one message and reassignment revokes former staff", async () => {
  const support = createSupportRequestHandler({firestore: db, HttpsError,
    assertOwner: async auth => { assert.equal(auth.token.role, 'owner'); },
    loadSupportAccount: async () => ({disabled: false, role: 'admin'}),
    getRuntimeConfig: async () => ({supportRequestsEnabled: true}),
    readAccountWriteLifecycle, recordAccountWriteLifecycle, now: () => clock});
  const call = (action, fields = {}, uid = 'alice', role = 'user') => support({
    auth: {uid, token: {role}}, app: {appId: 'local'}, data: {action, ...fields}});
  const ticket = await call('create', {id: 'local1', title: 'Hilfe', body: 'Local only', liveRequested: true});
  await call('assign', {id: ticket.id, revision: 0, targetUid: 'agent'}, 'owner', 'owner');
  await call('take', {id: ticket.id, revision: 1}, 'agent', 'admin');
  const message = {id: ticket.id, messageID: 'retry1', text: 'Local only'};
  await Promise.all([call('send', message), call('send', message)]);
  assert.equal((await db.collection(`supportRequests/${ticket.id}/messages`).get()).size, 1);
  assert.equal((await db.doc('supportRequestOperations/messageCapacity').get()).data().sentCount, 1);
  await call('assign', {id: ticket.id, revision: 2, targetUid: 'new-agent'}, 'owner', 'owner');
  await assert.rejects(call('messages', {id: ticket.id}, 'agent', 'admin'), error => error.code === 'permission-denied');
  await assert.rejects(call('send', {...message, messageID: 'after'}, 'agent', 'admin'), error => error.code === 'permission-denied');
});
test("support account purge deletes message subcollections before ticket", async () => {
  await db.doc('supportRequests/local').set({requester: 'alice', assignedTo: 'agent', status: 'in_progress'});
  const batch = db.batch();
  for (let n = 0; n < 105; n++) batch.set(db.doc(`supportRequests/local/messages/m${n}`), {text: 'Local fixture'});
  await batch.commit();
  await db.doc('accountCommerceLifecycle/alice').set({status: 'deleting', operationId: 'local-support-delete'});
  await createDirectChatPurger({firestore: db, HttpsError})({uid: 'alice', operationId: 'local-support-delete'});
  assert.equal((await db.doc('supportRequests/local').get()).exists, false);
  assert.equal((await db.collection('supportRequests/local/messages').get()).size, 0);
});

test("parallel owner edits commit only one revision and one audit record", async () => {
  await db.doc('system/runtimeConfig').set({directChatOperationsRevision: 0, directChatEnabled: false});
  const control = createChatOperationsHandler({firestore: db, HttpsError,
    assertOwner: async auth => { assert.equal(auth.token.role, 'owner'); },
    readAccountWriteLifecycle, recordAccountWriteLifecycle, invalidateRuntimeConfigCache: () => {}, now: () => clock});
  const change = note => ({auth: {uid: 'owner', token: {role: 'owner'}}, app: {appId: 'local'},
    data: {action: 'saveLimits', revision: 0, note, policy: config.directChatCostPolicy}});
  const results = await Promise.allSettled([control(change('first')), control(change('second'))]);
  assert.equal(results.filter(row => row.status === 'fulfilled').length, 1);
  assert.equal((await db.doc('system/runtimeConfig').get()).data().directChatOperationsRevision, 1);
  assert.equal((await db.collection('directChatOperationAudit').get()).size, 1);
});
