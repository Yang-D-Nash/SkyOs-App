"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const {runMerchWebhook, reconciler, order, event} = require("./helpers/stripe-merch-fixtures");
const {memoryFirestore} = require("./helpers/chat-memory-firestore");
const {createStripeWebhookHandler} = require("../src/payments/stripe-webhook-handler");
test("session/amount changed before commit cannot use an earlier order snapshot", async () => {
  for (const change of [{stripeCheckoutSessionId: "cs_changed"}, {totalAmount: 10}, {currency: "USD"}]) {
    const result = await runMerchWebhook({eventType: "checkout.session.completed",
      changeBeforeTransaction: data => Object.assign(data.get("orders/order1"), change)});
    assert.notEqual(result.order.paymentStatus, "confirmed"); assert.notEqual(result.ledger.paymentStatus, "confirmed");
  }
});
test("unknown events and unpaid completion cannot regress confirmed or review-required payment", async () => {
  for (const status of ["confirmed", "inventory_review_required", "refunded", "cancelled"]) {
    for (const type of ["checkout.session.completed", "checkout.session.expired", "unrelated.event"]) {
      const result = await runMerchWebhook({eventType: type, orderChange: {paymentStatus: status}, eventChange: {payment_status: "unpaid"}});
      assert.equal(result.order.paymentStatus, status);
    }
  }
});
test("missing or misbound financial evidence is not recreated by a verified callback", async () => {
  for (const foreign of [false, true]) {
    const result = await runMerchWebhook({eventType: "checkout.session.completed", changeBeforeTransaction: data => {
      if (foreign) data.get("orderFinancials/order1").orderOwnerUid = "B"; else data.delete("orderFinancials/order1");
    }});
    assert.equal(result.response.statusCode, 503); assert.equal(result.order.paymentStatus, "pending");
    assert.equal(result.db.data.has("orderFinancials/order1"), foreign);
  }
});
test("failed/expired payment updates public and private status and releases inventory only once", async () => {
  for (const type of ["checkout.session.async_payment_failed", "checkout.session.expired"]) {
    const db = memoryFirestore({"orders/order1": order({inventoryReservations: [{productId: "shirt", quantity: 1}]}),
      "orderFinancials/order1": {orderOwnerUid: "A", paymentStatus: "pending"}, "merchandise/shirt": {stockQuantity: 9}});
    const apply = reconciler(db); await apply(event(type)); await apply(event(type));
    assert.equal(db.data.get("merchandise/shirt").stockQuantity, 10);
    assert.equal(db.data.get("orders/order1").paymentStatus, db.data.get("orderFinancials/order1").paymentStatus);
    const paid = await apply(event()); assert.equal(paid.body.inventoryReviewRequired, true);
    assert.equal(db.data.get("merchandise/shirt").stockQuantity, 10);
  }
});
test("transaction failure leaves order, private ledger and inventory unchanged", async () => {
  const db = memoryFirestore({"orders/order1": order(), "orderFinancials/order1": {orderOwnerUid: "A", paymentStatus: "pending"}});
  const original = db.runTransaction; db.runTransaction = action => original(async tx => {
    const update = tx.update; tx.update = (ref, value) => { if (ref.path.startsWith("orderFinancials/")) throw Error("simulated failure"); update(ref, value); };
    return action(tx);
  });
  await assert.rejects(reconciler(db)(event()), /simulated failure/);
  assert.equal(db.data.get("orders/order1").paymentStatus, "pending");
});
test("legacy public/private status disagreement is a repair case, not overwritten by another payment event", async () => {
  const result = await runMerchWebhook({eventType: "checkout.session.completed",
    changeBeforeTransaction: data => { data.get("orderFinancials/order1").paymentStatus = "confirmed"; }});
  assert.equal(result.response.statusCode, 503); assert.equal(result.order.paymentStatus, "pending");
  assert.equal(result.ledger.paymentStatus, "confirmed");
});
test("HTTP signature rejection and malformed verified JSON never dispatch financial handlers", async () => {
  let dispatches = 0;
  const deps = {loadSecret: () => "fake", verifySignature: () => { throw Error("bad signature"); },
    processCheckoutSubscription: async () => { dispatches++; }, logger: {error() {}}};
  for (const verifySignature of [deps.verifySignature, () => {}]) {
    const response = {code: null, status(code) {this.code = code; return this;}, send() {}};
    await createStripeWebhookHandler({...deps, verifySignature})({method: "POST", headers: {}, rawBody: Buffer.from("not-json")}, response);
    assert.equal(response.code, 400);
  }
  assert.equal(dispatches, 0);
});
