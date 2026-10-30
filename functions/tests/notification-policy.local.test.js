"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const p = require("../src/notifications/policy");
test("notification defaults are opt-in, unknown categories cannot enable delivery", () => {
  assert.deepEqual(p.preferences({chats: "true", marketing: true}), {chats: false, orders: false, support: false});
});
test("event identity is stable and contains only allowlisted neutral copy", () => {
  const first = p.event("alice", "chat_message", "chat1", "send1", 100);
  const second = p.event("alice", "chat_message", "chat1", "send1", 200);
  assert.equal(first.id, second.id);
  assert.notEqual(first.id, p.event("bob", "chat_message", "chat1", "send1", 100).id);
  assert.equal(Object.hasOwn(first, "token"), false);
  assert.throws(() => p.event("alice", "marketing", "chat1", "1", 100));
});
test("payload envelope rejects arbitrary versions and paths", () => {
  assert.equal(p.envelope({v: "2", eventId: "x", uid: "alice"}), null);
  assert.equal(p.envelope({v: "1", eventId: "../users", uid: "alice"}), null);
  const id = p.hash("local-event");
  assert.deepEqual(p.envelope({v: "1", eventId: id, uid: "alice", url: "https://evil.invalid"}), {v: "1", eventId: id, uid: "alice"});
});
test("notification exports are bounded, App Check protected and default-gated", async () => {
  const {createNotificationExports} = require("../src/notifications/exports");
  const wrap = (options, handler) => ({options, handler});
  const result = createNotificationExports({admin: {firestore: () => ({}), messaging: () => ({}), auth: () => ({})},
    onCall: wrap, onDocumentCreated: wrap, onDocumentWritten: wrap, HttpsError: Error,
    readAccountWriteLifecycle: async () => {}, recordAccountWriteLifecycle: () => {}});
  assert.equal(Object.keys(result).length, 6);
  assert.equal(result.notificationsV1.options.enforceAppCheck, true);
  for (const value of Object.values(result)) { assert.equal(value.options.minInstances, 0); assert.equal(value.options.maxInstances, 1); }
  assert.equal(await result.notificationChatMessage.handler({}), undefined);
});
