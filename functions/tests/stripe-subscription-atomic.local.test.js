"use strict";
const test = require("node:test"), assert = require("node:assert/strict"), crypto = require("node:crypto");
const {memoryFirestore} = require("./helpers/chat-memory-firestore");
const {initial, input, fixture, NOW} = require("./helpers/stripe-subscription-fixtures");
const {createStripeWebhookHandler} = require("../src/payments/stripe-webhook-handler");
const {verifyStripeWebhookSignature} = require("../src/payments/stripe-checkout");
function harness(extra = {}) { return fixture(memoryFirestore({...initial(), ...extra})); }
test("unpaid subscription completion never grants plan limits or confirms admission", async () => {
  const f = harness(); await f.apply(input({paid: false}));
  assert.equal(f.db.data.get("users/A").aiSubscriptionStatus, "checkout_pending");
  assert.equal(f.db.data.get("users/A").quotaPlan, "free");
  assert.equal(f.db.data.get("users/A/entitlements/ai").status, "checkout_pending");
  assert.equal(f.db.data.get("aiSubscriptionPurchaseGates/A").status, "reserved");
});
test("verified paid subscription writes profile, canonical, event and admission together; duplicate preserves quotas", async () => {
  const f = harness(); await f.apply(input());
  assert.equal(f.db.data.get("users/A/entitlements/ai").status, "active");
  assert.equal(f.db.data.get("aiSubscriptionPurchaseGates/A").status, "confirmed");
  f.db.data.get("users/A").aiTextRequestsPerDay = 7;
  assert.equal((await f.apply(input())).duplicated, true); assert.equal(f.db.data.get("users/A").aiTextRequestsPerDay, 7);
});
test("late paid or unpaid checkout cannot undo newer cancellation or active subscription", async () => {
  const f = harness(); await f.apply(input());
  const unpaid = await f.apply(input({paid: false, id: "evt_unpaid", created: NOW/1000}));
  assert.equal(unpaid.reviewRequired, true); assert.equal(f.db.data.get("users/A").aiSubscriptionStatus, "active");
  await f.apply(input({type: "customer.subscription.deleted", id: "evt_cancel", created: NOW/1000-2}));
  const old = await f.apply(input({id: "evt_old_paid"}));
  assert.equal(old.reviewRequired, true); assert.equal(f.db.data.get("users/A/entitlements/ai").status, "canceled");
});
test("active native provider, deleted/missing/managed account and bad mapping go to review, never a grant", async () => {
  for (const extra of [{"users/A": {role: "user", aiSubscriptionProvider: "app_store", aiSubscriptionStatus: "active"}},
    {"users/A": {role: "owner"}}, {"accountCommerceLifecycle/A": {status: "deleting"}}, {"appConfig/paymentMethods": {}}]) {
    const f = harness(extra), before = structuredClone(f.db.data.get("users/A"));
    assert.equal((await f.apply(input())).reviewRequired, true); assert.deepEqual(f.db.data.get("users/A"), before);
    assert.equal(f.db.data.has("users/A/entitlements/ai"), false);
  }
  const f = harness(); f.db.data.delete("users/A"); assert.equal((await f.apply(input())).reviewRequired, true);
  assert.equal(f.db.data.has("users/A"), false);
});
test("wrong Stripe customer, subscription, account and unbound session cannot overwrite another purchase", async () => {
  for (const mutate of [v => {v.expectedUid = "B";}, v => {v.object.id = "cs_other"; delete v.object.metadata.purchaseRequestID;},
    v => {v.object.customer = "cus_other";}, v => {v.object.subscription = "sub_other";}]) {
    const f = harness({"users/A": {role: "user", aiSubscriptionProvider: "stripe", aiSubscriptionStatus: "checkout_pending",
      aiSubscriptionStripeCustomerId: "cus_local", aiSubscriptionStripeSubscriptionId: "sub_local", aiSubscriptionStripeCheckoutSessionId: "cs_local"}});
    const value = input(); mutate(value); assert.equal((await f.apply(value)).reviewRequired, true);
    assert.equal(f.db.data.has("users/A/entitlements/ai"), false);
  }
});
test("projection failure rolls back the entire Stripe subscription settlement", async () => {
  const db = memoryFirestore(initial()), f = fixture(db, {canonicalPayload: () => { throw Error("projection failure"); }});
  await assert.rejects(f.apply(input()), /projection failure/);
  assert.equal(db.data.get("users/A").quotaPlan, "free"); assert.equal(db.data.get("aiSubscriptionPurchaseGates/A").status, "reserved");
});
test("actual HMAC verifier accepts local signed bytes and rejects tampering and old signatures before dispatch", async () => {
  const secret = "whsec_local_fake", time = Math.floor(Date.now()/1000), body = Buffer.from(JSON.stringify({type: "test.local", data: {object: {}}}));
  const sign = (bytes, at) => `t=${at},v1=${crypto.createHmac("sha256", secret).update(`${at}.${bytes.toString("utf8")}`).digest("hex")}`;
  let dispatches = 0;
  const handler = createStripeWebhookHandler({loadSecret: () => secret, verifySignature: verifyStripeWebhookSignature,
    processCheckoutSubscription: async () => {dispatches++; return {handled: true};}, logger: {error() {}}});
  for (const [bytes, signature, expected] of [[body, sign(body,time), 200], [Buffer.from("{}"), sign(body,time), 400], [body, sign(body,time-1000), 400]]) {
    const response = {status(code) {this.code = code; return this;}, send() {}, json() {}};
    await handler({method: "POST", rawBody: bytes, headers: {"stripe-signature": signature}}, response); assert.equal(response.code, expected);
  }
  assert.equal(dispatches, 1);
});
