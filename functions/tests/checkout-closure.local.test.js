"use strict";
// Real closure module, deterministic memory adapter; not a Firestore race/emulator proof.
const test = require("node:test");
const assert = require("node:assert/strict");
const {memoryFirestore} = require("./helpers/chat-memory-firestore");
const policy = require("../src/payments/merch-checkout-request-policy");
const {createMerchCheckoutRequestClosure} = require("../src/payments/merch-checkout-request-closure");
class HttpsError extends Error { constructor(code, message) { super(message); this.code = code; } }
const requestID = "11111111-1111-4111-8111-111111111111";
const uid = "account-a";
const key = policy.requestKey(uid, requestID, HttpsError);
const requestPath = `${policy.COLLECTION}/${key}`;
const orderID = `checkout_${key}`;
function fixture(seed = {}) {
  const db = memoryFirestore(seed);
  const close = createMerchCheckoutRequestClosure({firestore: db, HttpsError, now: () => 123,
    readOrderLifecycle: async () => null, recordAccountWriteLifecycle: () => {}});
  return {db, close: (overrides = {}) => close({uid, requestID, protocolVersion: 2, ...overrides})};
}
test("unknown request closes once, retry returns the same terminal receipt", async () => {
  const f = fixture(); const first = await f.close(); const second = await f.close();
  assert.deepEqual(first, second); assert.equal(first.state, "closed_without_order");
  assert.equal((await f.db.collection("orders").doc(orderID).get()).exists, false);
});
test("accepted order is not cancelled or overwritten by closure", async () => {
  const order = {orderOwnerUid: uid, paymentStatus: "confirmed"};
  const f = fixture({[requestPath]: {ownerUID: uid, orderID}, [`orders/${orderID}`]: order});
  assert.equal((await f.close()).state, "order_exists");
  assert.deepEqual((await f.db.collection("orders").doc(orderID).get()).data(), order);
});
test("foreign owner cannot receive a closure receipt", async () => {
  const f = fixture({[requestPath]: {ownerUID: "account-b", orderID}});
  await assert.rejects(f.close(), error => error.code === "permission-denied");
});
test("prepared request without an order stays unresolved", async () => {
  const f = fixture({[requestPath]: {ownerUID: uid, orderID}});
  await assert.rejects(f.close(), error => error.code === "failed-precondition");
});
test("orphan financial record cannot become a no-order receipt", async () => {
  const f = fixture({[`orderFinancials/${orderID}`]: {orderOwnerUid: uid}});
  await assert.rejects(f.close(), error => error.code === "failed-precondition");
});
test("legacy protocol cannot close an unknown request", async () => {
  await assert.rejects(fixture().close({protocolVersion: 1}), error => error.code === "failed-precondition");
});
