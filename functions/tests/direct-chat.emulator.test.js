"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const admin = require("firebase-admin");
const {initializeTestEnvironment, assertFails} = require("@firebase/rules-unit-testing");
const {doc, getDoc, setDoc, deleteDoc} = require("firebase/firestore");
const {HttpsError} = require("firebase-functions/v2/https");
const {createDirectChatHandler} = require("../src/chat/direct-chat-handler");
const {createDirectChatPurger} = require("../src/chat/direct-chat-cleanup");
const {readAccountWriteLifecycle, recordAccountWriteLifecycle} = require("../src/security/account-commerce-lifecycle");
const {pairID} = require("../src/chat/direct-chat-policy");
const {createChatOperationsHandler} = require("../src/chat/direct-chat-operations");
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
    firestore: {rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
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
      'directChatOperations/dailyCapacity', 'directChatReports/private', 'directChatOperationAudit/private']) {
      await assertFails(getDoc(doc(client, key)));
      await assertFails(setDoc(doc(client, key), {bypass: true}));
      await assertFails(deleteDoc(doc(client, key)));
    }
  }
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
