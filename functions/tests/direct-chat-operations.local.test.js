"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const {memoryFirestore} = require("./helpers/chat-memory-firestore");
const {createChatOperationsHandler} = require("../src/chat/direct-chat-operations");
class HttpsError extends Error { constructor(code, message) { super(message); this.code = code; } }
const clock = 1792872000000;
const limits = {dailyActions: 3000, dailySendAttempts: 500, perUserDailyActions: 200, perUserDailySendAttempts: 50};
function fixture(raw = {}) {
  const db = memoryFirestore({'system/runtimeConfig': raw,
    'directChatOperations/dailyCapacity': {day: Math.floor(clock / 86400000), actions: 14, sendAttempts: 3}});
  let invalidations = 0;
  const handler = createChatOperationsHandler({firestore: db, HttpsError,
    assertOwner: async request => { if (!request) throw new HttpsError("unauthenticated", "No auth"); },
    readAccountWriteLifecycle: async (tx, store, uid) => {
      const ref = store.collection("accountCommerceLifecycle").doc(uid);
      const row = await tx.get(ref);
      if (row.exists && row.data().status !== "active") throw new HttpsError("failed-precondition", "Deleting");
      return ref;
    }, recordAccountWriteLifecycle: (tx, ref) => tx.set(ref, {status: "active"}),
    invalidateRuntimeConfigCache: () => invalidations++, now: () => clock});
  return {db, handler, invalidations: () => invalidations};
}
const request = (action, data = {}) => ({auth: {uid: "owner", token: {role: "owner"}}, app: {appId: "local"}, data: {action, ...data}});
test("operations require verified owner role and App Check", async () => {
  const {handler} = fixture();
  await assert.rejects(handler({...request("status"), auth: {uid: "user", token: {role: "admin"}}}), error => error.code === "permission-denied");
  await assert.rejects(handler({...request("status"), app: null}), error => error.code === "failed-precondition");
});
test("status is read-only and contains aggregates but no message content", async () => {
  const {handler, db, invalidations} = fixture();
  const before = structuredClone([...db.data]);
  const result = await handler(request("status"));
  assert.equal(result.actions, 14); assert.equal(result.sendAttempts, 3);
  assert.equal(result.enabled, false); assert.equal(result.euroCost, null);
  assert.equal(result.policy.dailyActions, null);
  assert.equal(result.messages, undefined);
  assert.deepEqual([...db.data], before); assert.equal(invalidations(), 0);
});
test("saving limits keeps rollout gates unchanged and writes audit without resetting usage", async () => {
  const {handler, db, invalidations} = fixture({directChatEnabled: false, unrelatedFlag: true});
  const result = await handler(request("saveLimits", {revision: 0, policy: limits, note: "Limited free launch"}));
  assert.equal(result.revision, 1); assert.equal(result.enabled, false);
  assert.equal(result.deletionReady, false); assert.equal(result.actions, 14);
  const runtime = db.data.get('system/runtimeConfig');
  assert.equal(runtime.unrelatedFlag, true);
  assert.deepEqual(runtime.directChatCostPolicy, limits);
  assert.equal([...db.data.keys()].filter(key => key.startsWith('directChatOperationAudit/')).length, 1);
  assert.equal(invalidations(), 1);
});
test("stale revision and inconsistent limits fail without writing", async () => {
  const {handler, db} = fixture({directChatOperationsRevision: 2});
  const before = structuredClone([...db.data]);
  await assert.rejects(handler(request("saveLimits", {revision: 0, policy: limits, note: "stale"})), error => error.code === "aborted");
  await assert.rejects(handler(request("saveLimits", {revision: 2, policy: {...limits, dailyActions: 100}, note: "bad limits"})), error => error.code === "invalid-argument");
  assert.deepEqual([...db.data], before);
});
test("pause changes only chat flag and revision; cannot enable via unknown action", async () => {
  const {handler, db} = fixture({directChatEnabled: true, uploadsEnabled: true, directChatDeletionReady: true});
  await handler(request("pause", {revision: 0, note: "Cost review"}));
  const runtime = db.data.get('system/runtimeConfig');
  assert.equal(runtime.directChatEnabled, false); assert.equal(runtime.uploadsEnabled, true);
  assert.equal(runtime.directChatDeletionReady, true);
  await assert.rejects(handler(request("enable")), error => error.code === "invalid-argument");
});
