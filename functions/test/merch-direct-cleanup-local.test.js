"use strict";
const {test} = require("node:test");
const assert = require("node:assert/strict");
const {createMerchCheckoutRequestCleanup} = require("../src/payments/merch-order-persistence");
class Failure extends Error {}
function harness(status = "deleting") {
  const rows = new Map([
    ["merchCheckoutRequests/a", {ownerUID: "A"}],
    ["merchDirectOrderRequests/a", {ownerUID: "A"}],
    ["merchDirectOrderRequests/b", {ownerUID: "B"}],
    ["orders/a", {orderOwnerUid: "A"}],
    ["orderFinancials/a", {orderOwnerUid: "A"}],
  ]);
  const firestore = {
    collection: (name) => ({doc: (id) => ({key: `${name}/${id}`}),
      where: (field, operator, value) => ({limit: (count) => ({name, field, value, count})})}),
    runTransaction: async (body) => body({
      get: async (ref) => {
        if (ref.key) return {data: () => ({status, operationId: "delete-a"})};
        const docs = [...rows].filter(([key, data]) => key.startsWith(ref.name + "/") && data[ref.field] === ref.value)
            .slice(0, ref.count).map(([key]) => ({ref: {key}}));
        return {docs, size: docs.length};
      },
      update: () => {}, delete: (ref) => rows.delete(ref.key),
    }),
  };
  return {rows, cleanup: createMerchCheckoutRequestCleanup({firestore, HttpsError: Failure})};
}
test("confirmed deleting owner cleans hosted/direct references, never foreign records or financial history", async () => {
  const h = harness();
  await h.cleanup({uid: "A", operationId: "delete-a"});
  assert.equal(h.rows.has("merchDirectOrderRequests/a"), false);
  assert.equal(h.rows.has("merchCheckoutRequests/a"), false);
  assert.equal(h.rows.has("merchDirectOrderRequests/b"), true);
  assert.equal(h.rows.has("orders/a"), true);
  assert.equal(h.rows.has("orderFinancials/a"), true);
  await h.cleanup({uid: "A", operationId: "delete-a"}); // Idempotent replay.
});
test("missing or mismatched deletion authority removes nothing", async () => {
  for (const [status, operationId] of [["active", "delete-a"], ["deleting", "wrong"]]) {
    const h = harness(status);
    await assert.rejects(h.cleanup({uid: "A", operationId}));
    assert.equal(h.rows.size, 5);
  }
});
