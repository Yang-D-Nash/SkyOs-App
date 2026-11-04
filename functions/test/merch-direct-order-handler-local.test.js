"use strict";
const {test} = require("node:test");
const assert = require("node:assert/strict");
const {createDirectOrderHandler} = require("../src/payments/merch-direct-order-handler");
class Failure extends Error { constructor(code, message) { super(message); this.code = code; } }
const payload = {directOrderRequestID: "12345678-1234-4234-8234-123456789abc", items: [{id: "piece", quantity: 1}]};
function harness() {
  const records = new Map();
  let reservations = 0;
  let tail = Promise.resolve();
  const firestore = {collection: (collection) => ({doc: (id) => ({id, key: `${collection}/${id}`,
    get: async () => ({exists: records.has(`${collection}/${id}`), data: () => records.get(`${collection}/${id}`)})})})};
  const handler = createDirectOrderHandler({firestore, HttpsError: Failure,
    normalize: async (_, auth) => ({orderData: {orderOwnerUid: auth.uid}, financialSnapshot: {}}),
    finalize: (data) => data,
    persist: async (order, data, finance, request) => {
      const operation = tail.then(() => {
        const existing = records.get(request.ref.key);
        if (existing) {
          if (existing.fingerprint !== request.data.fingerprint) throw new Failure("already-exists", "conflict");
          return false;
        }
        records.set(request.ref.key, request.data);
        records.set(order.key, data);
        reservations += 1;
        return true;
      });
      tail = operation.catch(() => {});
      return operation;
    }});
  return {handler, records, reservations: () => reservations};
}
test("parallel identical attempts return one order and reserve once in serialized memory adapter", async () => {
  const h = harness();
  const replies = await Promise.all(Array.from({length: 20}, () => h.handler(payload, {uid: "A"})));
  assert.equal(new Set(replies.map((reply) => reply.orderId)).size, 1);
  assert.equal(h.reservations(), 1);
});
test("lost response then new handler invocation replays committed request", async () => {
  const h = harness();
  const first = await h.handler(payload, {uid: "A"}); // Simulate committed response lost before client receipt.
  const retry = await h.handler(JSON.parse(JSON.stringify(payload)), {uid: "A"});
  assert.equal(retry.orderId, first.orderId);
  assert.equal(retry.replayed, true);
  assert.equal(h.reservations(), 1);
});
test("changed intent cannot reuse a committed ID; another owner is isolated", async () => {
  const h = harness();
  const first = await h.handler(payload, {uid: "A"});
  await assert.rejects(h.handler({...payload, items: [{id: "other"}]}, {uid: "A"}), {code: "already-exists"});
  const other = await h.handler(payload, {uid: "B"});
  assert.notEqual(first.orderId, other.orderId);
  assert.equal(h.reservations(), 2);
});
test("missing authentication or request identity never creates an order", async () => {
  const h = harness();
  await assert.rejects(h.handler(payload, null), {code: "unauthenticated"});
  await assert.rejects(h.handler({items: []}, {uid: "A"}), {code: "invalid-argument"});
  assert.equal(h.reservations(), 0);
});
