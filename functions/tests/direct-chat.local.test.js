"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const {memoryFirestore} = require("./helpers/chat-memory-firestore");
const {createDirectChatHandler} = require("../src/chat/direct-chat-handler");
const {createDirectChatPurger} = require("../src/chat/direct-chat-cleanup");
const {createDirectChatModerationHandler} = require("../src/chat/direct-chat-moderation");
const {sanitizeChatCostPolicy, reserveChatDay} = require("../src/chat/direct-chat-cost-policy");
const {pairID} = require("../src/chat/direct-chat-policy");
class HttpsError extends Error { constructor(code, message) { super(message); this.code = code; } }
const clock = 1792872000000;
const limits = {dailyActions: 100, dailySendAttempts: 50, perUserDailyActions: 30, perUserDailySendAttempts: 20};
const config = {directChatEnabled: true, directChatModerationReady: true, directChatDeletionReady: true,
  directChatCostPolicy: limits};
const id = pairID("alice", "bob");
const initial = () => ({
  'directChatAccounts/alice': {handle: "alice_22", name: "Alice"},
  'directChatAccounts/bob': {handle: "bob_22", name: "Bob"},
  'directChatHandles/bob_22': {uid: "bob"},
  [`directChats/${id}`]: {members: ["alice", "bob"], status: "active", requestedBy: "alice", sequence: 0},
  [`directChatInboxes/alice/items/${id}`]: {status: "active", updatedAt: clock},
  [`directChatInboxes/bob/items/${id}`]: {status: "active", updatedAt: clock},
});
const request = (action, extra = {}, uid = "alice") => ({auth: {uid, token: {}}, app: {appId: "local"},
  data: {action, chatID: id, ...extra}});
async function barrier(tx, db, uid) {
  const ref = db.collection("accountCommerceLifecycle").doc(uid);
  const value = await tx.get(ref);
  if (value.exists && value.data().status !== "active") throw new HttpsError("failed-precondition", "Deleting");
  return ref;
}
const record = (tx, ref) => tx.set(ref, {status: "active"}, {merge: true});
function fixture(seed = initial(), settings = config) {
  const db = memoryFirestore(seed);
  const handler = createDirectChatHandler({firestore: db, HttpsError, getRuntimeConfig: async () => settings,
    readAccountWriteLifecycle: barrier, recordAccountWriteLifecycle: record, now: () => clock});
  return {db, handler};
}
const rejects = (action, code) => assert.rejects(action, error => error.code === code);

test("auth, App Check, rollout gates and missing cost policy fail closed", async () => {
  await rejects(fixture().handler({...request("profile"), auth: null}), "unauthenticated");
  await rejects(fixture().handler({...request("profile"), app: null}), "failed-precondition");
  for (const flag of ["directChatEnabled", "directChatModerationReady", "directChatDeletionReady"]) {
    await rejects(fixture(initial(), {...config, [flag]: false}).handler(request("profile")), "unavailable");
  }
  await rejects(fixture(initial(), {...config, directChatCostPolicy: {}}).handler(request("profile")), "unavailable");
});
test("message retry preserves one message; conflicting ID is rejected", async () => {
  const {db, handler} = fixture();
  await handler(request("send", {messageID: "m1", text: "Hallo"}));
  await handler(request("send", {messageID: "m1", text: "Hallo"}));
  assert.equal(db.data.get(`directChats/${id}`).sequence, 1);
  assert.equal([...db.data.keys()].filter(key => key.includes('/messages/')).length, 1);
  await rejects(handler(request("send", {messageID: "m1", text: "Anders"})), "already-exists");
});
test("foreign reads, sends, and self-acceptance are rejected", async () => {
  const {handler} = fixture();
  await rejects(handler(request("messages", {}, "eve")), "permission-denied");
  await rejects(handler(request("send", {messageID: "m1", text: "Hallo"}, "eve")), "permission-denied");
  const seed = initial(); seed[`directChats/${id}`].status = "pending";
  await rejects(fixture(seed).handler(request("accept")), "failed-precondition");
  await fixture(seed).handler(request("accept", {}, "bob"));
});
test("blocking, suspension and deletion prevent send", async () => {
  const {db, handler} = fixture();
  await handler(request("block"));
  assert.equal(db.data.get(`directChats/${id}`).status, "blocked");
  await rejects(handler(request("send", {messageID: "m1", text: "Hallo"})), "failed-precondition");
  for (const uid of ["alice", "bob"]) {
    const seed = initial(); seed[`directChatAccounts/${uid}`].disabled = true;
    await rejects(fixture(seed).handler(request("send", {messageID: "m1", text: "Hallo"})), "permission-denied");
    const deleting = initial(); deleting[`accountCommerceLifecycle/${uid}`] = {status: "deleting"};
    await rejects(fixture(deleting).handler(request("send", {messageID: "m1", text: "Hallo"})), "failed-precondition");
  }
});
test("global and per-user quotas reject before message write", async () => {
  const day = Math.floor(clock / 86400000);
  const seed = initial(); seed['directChatOperations/dailyCapacity'] = {day, actions: 100, sendAttempts: 0};
  const {db, handler} = fixture(seed);
  await rejects(handler(request("send", {messageID: "m1", text: "Hallo"})), "resource-exhausted");
  assert.equal(db.data.get(`directChats/${id}`).sequence, 0);
  const userSeed = initial(); userSeed['directChatLimits/alice'] = {day, dayCount: 30, minute: 0, requestCount: 0, sendAttempts: 0};
  await rejects(fixture(userSeed).handler(request("profile")), "resource-exhausted");
});
test("invalid policy/counters rejected; day reset and exact cap work", () => {
  assert.equal(sanitizeChatCostPolicy({dailyActions: "100"}).dailyActions, null);
  assert.equal(reserveChatDay(limits, {day: 1, actions: NaN, sendAttempts: 0}, 1, "send").allowed, false);
  assert.equal(reserveChatDay(limits, {day: 1, actions: 99, sendAttempts: 49}, 1, "send").allowed, true);
  assert.equal(reserveChatDay(limits, {day: 1, actions: 100, sendAttempts: 50}, 2, "send").ledger.actions, 1);
});
test("block remains available at exhausted regular global and account quotas", async () => {
  const day = Math.floor(clock / 86400000), minute = Math.floor(clock / 60000);
  const seed = initial();
  seed['directChatOperations/dailyCapacity'] = {day, actions: 100, sendAttempts: 50};
  seed['directChatLimits/alice'] = {day, minute, dayCount: 30, minuteCount: 120, sendAttempts: 20, requestCount: 10};
  const {db, handler} = fixture(seed);
  await handler(request("block"));
  assert.equal(db.data.get(`directChats/${id}`).status, "blocked");
  assert.equal(db.data.get('directChatOperations/dailyCapacity').actions, 100);
  assert.equal(db.data.get('directChatLimits/alice').safetyDayCount, 1);
});
test("safety channel has its own daily abuse limit", async () => {
  const day = Math.floor(clock / 86400000), minute = Math.floor(clock / 60000);
  const seed = initial();
  seed['directChatLimits/alice'] = {day, minute, dayCount: 0, minuteCount: 0, safetyDayCount: 20};
  await rejects(fixture(seed).handler(request("block")), "resource-exhausted");
});
test("message pagination returns 40 then older rows; invalid IDs rejected", async () => {
  const seed = initial();
  for (let n = 1; n <= 45; n++) seed[`directChats/${id}/messages/m${n}`] =
    {sequence: n, text: `Text ${n}`, sender: "bob", sentAt: clock};
  const {handler} = fixture(seed);
  const first = await handler(request("messages"));
  assert.equal(first.items.length, 40);
  assert.equal(first.cursor, 6);
  const older = await handler(request("messages", {cursor: first.cursor}));
  assert.equal(older.items.length, 5);
  assert.equal(older.cursor, null);
  await rejects(handler(request("messages", {chatID: "../private"})), "invalid-argument");
});
test("report contains at most five messages and cannot be duplicated", async () => {
  const seed = initial();
  for (let n = 1; n <= 8; n++) seed[`directChats/${id}/messages/m${n}`] = {sequence: n, text: `Text ${n}`, sender: "bob", sentAt: clock};
  const {db, handler} = fixture(seed);
  await handler(request("report", {reason: "Spam"}));
  const report = db.data.get(`directChatReports/${pairID("alice", id)}`);
  assert.equal(report.excerpt.length, 5);
  assert.equal(report.excerpt[0].sequence, 8);
  await rejects(handler(request("report", {reason: "Spam"})), "already-exists");
});
test("moderation requires owner claim and rejects stale decisions", async () => {
  const reportID = pairID("alice", id);
  const seed = initial(); seed[`directChatReports/${reportID}`] = {reporter: "alice", reported: "bob", status: "open", revision: 1};
  const db = memoryFirestore(seed);
  const handler = createDirectChatModerationHandler({firestore: db, HttpsError,
    assertOwner: async () => {}, readAccountWriteLifecycle: barrier, recordAccountWriteLifecycle: record});
  await rejects(handler(request("list")), "permission-denied");
  const ownerRequest = request("resolve", {reportID, revision: 0, decision: "suspend", note: "Spam"}, "owner");
  ownerRequest.auth.token.role = "owner";
  await rejects(handler(ownerRequest), "aborted");
  assert.equal(db.data.get('directChatAccounts/bob').disabled, undefined);
});
test("cleanup rejects wrong operation then removes messages, references and account only", async () => {
  const seed = initial(); seed['accountCommerceLifecycle/alice'] = {status: "deleting", operationId: "op1"};
  for (let n = 0; n < 105; n++) seed[`directChats/${id}/messages/m${n}`] = {text: "local fixture"};
  seed['directChatReports/r1'] = {reported: "alice"};
  seed['directChatHandles/alice_22'] = {uid: "alice"};
  seed['directChatLimits/alice'] = {dayCount: 1};
  const db = memoryFirestore(seed);
  const purge = createDirectChatPurger({firestore: db, HttpsError, now: () => clock});
  await rejects(purge({uid: "alice", operationId: "wrong"}), "aborted");
  assert.equal(db.data.has(`directChats/${id}`), true);
  const result = await purge({uid: "alice", operationId: "op1"});
  assert.equal(result.messages, 105);
  assert.equal(db.data.has(`directChats/${id}`), false);
  assert.equal(db.data.has(`directChatInboxes/bob/items/${id}`), false);
  assert.equal(db.data.has('directChatAccounts/alice'), false);
  assert.equal(db.data.has('directChatAccounts/bob'), true);
  assert.equal(db.data.get('accountCommerceLifecycle/alice').status, "deleting");
});
