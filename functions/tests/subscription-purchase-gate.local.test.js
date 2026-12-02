"use strict";
const test = require("node:test"), assert = require("node:assert/strict"), {randomUUID} = require("node:crypto");
const {HttpsError} = require("firebase-functions/v2/https");
const {memoryFirestore} = require("./helpers/chat-memory-firestore");
const {createSubscriptionPurchaseHandlers} = require("../src/payments/subscription-purchase-exports");
const {subscriptionPurchaseIssue, configuredPurchaseProduct} = require("../src/payments/subscription-purchase-policy");
const {settings, dependencies, intent} = require("./helpers/subscription-purchase-fixtures");

function harness(extra = {}) {
  const db = memoryFirestore({"users/A": {role: "user", aiAccessEnabled: true}, "appConfig/paymentMethods": settings, ...extra});
  return {db, ...createSubscriptionPurchaseHandlers(dependencies(db))};
}
for (const status of ["active", "trialing", "past_due", "unpaid", "pending", "paused", "incomplete", "checkout_pending", "unknown", 123]) {
  test(`blocks ${status} on either canonical or profile source`, async () => {
    for (const canonical of [false, true]) {
      const extra = canonical ? {"users/A/entitlements/ai": {status, provider: "stripe"}} :
        {"users/A": {role: "user", aiAccessEnabled: true, aiSubscriptionStatus: status, aiSubscriptionProvider: "stripe"}};
      const {gate, db} = harness(extra);
      await assert.rejects(gate.reserve(intent()), {code: "failed-precondition"});
      assert.equal(db.data.has("aiSubscriptionPurchaseGates/A"), false);
    }
  });
}
test("elapsed checkout, canceled but future period, malformed and unknown provider never imply free", () => {
  for (const user of [{aiSubscriptionStatus: "checkout_pending", aiSubscriptionCheckoutExpiresAtEpochSeconds: 1},
    {aiSubscriptionStatus: "canceled", aiSubscriptionCurrentPeriodEndEpochSeconds: 9999999999},
    {aiSubscriptionStatus: "inactive", aiSubscriptionCurrentPeriodEndEpochSeconds: "0"},
    {aiSubscriptionStatus: "inactive", aiSubscriptionProvider: "alien"}, {aiSubscriptionProvider: "stripe"},
    {aiSubscriptionStripeCheckoutSessionId: "cs_legacy"}, {aiSubscriptionCurrentPeriodEndEpochSeconds: 9999999999}]) {
    assert.notEqual(subscriptionPurchaseIssue({user}), null);
  }
});
test("fresh admission binds exact plan, period and product; replay blocked", async () => {
  const {gate, db} = harness(), value = intent();
  const {uid: _uid, ...fields} = value;
  assert.deepEqual(await gate.reserve(value), {...fields, accountID: "A", launchAllowed: true});
  assert.equal(db.data.get("aiSubscriptionPurchaseGates/A").status, "reserved");
  await assert.rejects(gate.reserve(value), {code: "failed-precondition"});
});
test("unknown native outcome survives process loss and blocks every other provider", async () => {
  const {gate, db} = harness(); await gate.reserve(intent());
  const restarted = createSubscriptionPurchaseHandlers(dependencies(db)).gate;
  for (const provider of ["app_store", "play_store", "stripe"]) await assert.rejects(restarted.reserve(intent(provider)), {code: "failed-precondition"});
});
test("explicit native SDK cancel is exact, idempotent, then fresh nonce can retry", async () => {
  const {gate} = harness(), value = intent(); await gate.reserve(value);
  await assert.rejects(gate.cancel({uid: "A", requestID: randomUUID()}));
  await assert.rejects(gate.cancel({uid: "B", requestID: value.requestID}));
  assert.deepEqual(await gate.cancel(value), {canceled: true});
  assert.deepEqual(await gate.cancel(value), {canceled: true});
  await assert.rejects(gate.reserve(value));
  assert.equal((await gate.reserve(intent("play_store"))).launchAllowed, true);
});
test("client-supplied UID cannot mutate a foreign account or settle a purchase", async () => {
  const {handle, db} = harness();
  await assert.rejects(handle({data: {...intent(), action: "reserve"}}), {code: "unauthenticated"});
  await assert.rejects(handle({auth: {uid: "B"}, data: {...intent(), accountID: "A", action: "reserve"}}), {code: "failed-precondition"});
  await assert.rejects(handle({auth: {uid: "A"}, data: {accountID: "A", action: "confirmVerified"}}), {code: "invalid-argument"});
  assert.equal(db.data.has("aiSubscriptionPurchaseGates/A"), false);
});
test("verified settlement needs matching product/provider and never grants entitlement itself", async () => {
  const {gate, db} = harness(), value = intent(); await gate.reserve(value);
  for (const override of [{provider: "play_store"}, {productID: "other"}, {status: "pending"}, {expires: true}]) {
    await gate.confirmVerified({uid: "A", provider: "app_store", productID: value.productID, status: "active", ...override});
    assert.equal(db.data.get("aiSubscriptionPurchaseGates/A").status, "reserved");
  }
  await gate.confirmVerified({uid: "A", provider: "app_store", productID: value.productID, status: "active"});
  assert.equal(db.data.get("aiSubscriptionPurchaseGates/A").status, "confirmed");
  assert.equal(db.data.has("users/A/entitlements/ai"), false);
  await assert.rejects(gate.reserve(intent()), {code: "failed-precondition"});
});
test("confirmed admission only reopens after explicit compatible terminal records", async () => {
  const {gate, db} = harness({"users/A": {role: "user", aiAccessEnabled: true, aiSubscriptionStatus: "expired", aiSubscriptionProvider: "app_store"},
    "users/A/entitlements/ai": {status: "expired", provider: "app_store", periodEndEpochSeconds: 1},
    "aiSubscriptionPurchaseGates/A": {...intent(), status: "confirmed"}});
  assert.equal((await gate.reserve(intent("play_store"))).launchAllowed, true);
  assert.equal(db.data.get("aiSubscriptionPurchaseGates/A").provider, "play_store");
});
test("Stripe retry reuses original checkout but cannot cancel or launch natively", async () => {
  const {gate, db} = harness(), value = intent("stripe"); await gate.reserve(value);
  const checkout = {sessionId: "cs_test", checkoutUrl: "https://checkout.stripe.com/test"};
  await gate.attachCheckout({...value, checkout});
  db.data.set("users/A", {role: "user", aiAccessEnabled: true, aiSubscriptionStatus: "checkout_pending", aiSubscriptionProvider: "stripe"});
  assert.deepEqual(await gate.reserve(intent("stripe")), {launchAllowed: false, requestID: value.requestID, checkout});
  await assert.rejects(gate.cancel(value)); await assert.rejects(gate.reserve(intent("play_store")));
  await gate.confirmVerified({uid: "A", provider: "stripe", status: "active", checkoutSessionID: "wrong"});
  assert.equal(db.data.get("aiSubscriptionPurchaseGates/A").status, "reserved");
  await gate.confirmVerified({uid: "A", provider: "stripe", status: "expired", checkoutSessionID: "cs_test", expires: true});
  assert.equal(db.data.get("aiSubscriptionPurchaseGates/A").status, "canceled");
});
test("verified Stripe webhook nonce handles response/attach race without pending downgrade", async () => {
  const {gate, db} = harness(), value = intent("stripe"); await gate.reserve(value);
  await gate.confirmVerified({uid: "A", provider: "stripe", status: "active", checkoutSessionID: "cs_verified", requestID: value.requestID});
  assert.equal(db.data.get("aiSubscriptionPurchaseGates/A").status, "confirmed");
  db.data.set("users/A", {role: "user", aiAccessEnabled: true, aiSubscriptionStatus: "active", aiSubscriptionProvider: "stripe"});
  await gate.attachCheckout({...value, checkout: {sessionId: "late"}, profileUpdates: {aiSubscriptionStatus: "checkout_pending"}});
  assert.equal(db.data.get("users/A").aiSubscriptionStatus, "active");
});
test("staff, lifecycle tombstones, disabled config, wrong period/id and malformed nonce fail closed", async () => {
  for (const extra of [{"users/A": {role: "owner", aiAccessEnabled: true}}, {"users/A": {role: "admin", aiAccessEnabled: true}},
    {"users/A": {role: "user", aiAccessEnabled: false}}, {"accountCommerceLifecycle/A": {status: "deleting"}},
    {"appConfig/paymentMethods": {aiSubscriptions: {enabled: false}}}]) {
    await assert.rejects(harness(extra).gate.reserve(intent()));
  }
  const {gate} = harness();
  for (const change of [{period: "weekly"}, {productID: "wrong"}, {requestID: "-".repeat(36)}, {plan: "free"}]) await assert.rejects(gate.reserve({...intent(), ...change}));
});
test("annual mapping cannot alias monthly iOS or another Play plan", () => {
  assert.equal(configuredPurchaseProduct(settings, "app_store", "creator", "yearly"), "ios.creator.year");
  const bad = structuredClone(settings); bad.aiSubscriptions.iosCreatorYearlyProductId = "ios.creator.month";
  assert.equal(configuredPurchaseProduct(bad, "app_store", "creator", "yearly"), null);
  assert.equal(configuredPurchaseProduct(settings, "play_store", "studio", "yearly"), "play.studio.year");
  for (const appID of [0, "0", "-1", "", true, "١٢"]) {
    const malformed = structuredClone(settings); malformed.aiSubscriptions.iosAppAppleId = appID;
    assert.equal(configuredPurchaseProduct(malformed, "app_store", "creator", "yearly"), null);
  }
  const stripe = structuredClone(settings); stripe.aiSubscriptions.studioPriceId = stripe.aiSubscriptions.creatorPriceId;
  assert.equal(configuredPurchaseProduct(stripe, "stripe", "creator", "monthly"), null);
});
test("paused native catalog remains valid for receipts; conflicting cross-period plans fail closed", () => {
  const {nativeSubscriptionProductMap} = require("../src/payments/native-subscription-catalog");
  const paused = structuredClone(settings); paused.aiSubscriptions.enabled = false;
  for (const [prefix, id] of [["ios", "ios.creator.year"], ["android", "play.creator.year"]]) {
    assert.equal(nativeSubscriptionProductMap(paused, prefix)[id], "creator");
  }
  paused.aiSubscriptions.androidCreatorYearlyProductId = paused.aiSubscriptions.androidStudioProductId;
  assert.deepEqual(nativeSubscriptionProductMap(paused, "android"), {});
});
test("Stripe adapter uses a stable idempotency key and server-created purchase metadata", async () => {
  const {createAiSubscriptionCheckoutSession} = require("../src/payments/stripe-checkout");
  const original = global.fetch, calls = [];
  global.fetch = async (url, options) => {
    calls.push({url, options});
    return {ok: true, json: async () => ({id: "cs_fake", url: "https://checkout.stripe.com/fake"})};
  };
  try {
    const requestID = randomUUID();
    const request = {secretKey: "fake-key", projectId: "demo-skydown-catalog", userId: "A", plan: "creator", priceId: "price_creator", platform: "web", purchaseRequestID: requestID};
    await createAiSubscriptionCheckoutSession(request); await createAiSubscriptionCheckoutSession(request);
    assert.equal(calls.length, 2);
    assert.equal(calls[0].options.headers["Idempotency-Key"], calls[1].options.headers["Idempotency-Key"]);
    assert.match(calls[0].options.headers["Idempotency-Key"], new RegExp(requestID));
    assert.equal(new URLSearchParams(calls[0].options.body).get("metadata[purchaseRequestID]"), requestID);
  } finally { global.fetch = original; }
});
test("a new canonical entitlement cannot be released by a delayed native cancel", async () => {
  const {gate, db} = harness(), value = intent(); await gate.reserve(value);
  db.data.set("users/A/entitlements/ai", {status: "active", provider: "app_store"});
  await assert.rejects(gate.cancel(value), {code: "failed-precondition"});
  assert.equal(db.data.get("aiSubscriptionPurchaseGates/A").status, "reserved");
});
test("deletion cleanup is operation-bound and never removes an unresolved lock", async () => {
  const {gate, db} = harness(), value = intent(); await gate.reserve(value);
  await assert.rejects(gate.cleanupDeletedAccount({uid: "A", operationID: "fake"}));
  db.data.set("accountCommerceLifecycle/A", {status: "deleting", operationId: "delete-1"});
  await assert.rejects(gate.cleanupDeletedAccount({uid: "A", operationID: "delete-1"}));
  db.data.set("aiSubscriptionPurchaseGates/A", {...value, status: "canceled"});
  await gate.cleanupDeletedAccount({uid: "A", operationID: "delete-1"});
  assert.equal(db.data.has("aiSubscriptionPurchaseGates/A"), false);
});
test("new callable rejects missing App Check before the admission handler can read or write", async () => {
  const fs = require("node:fs"), vm = require("node:vm");
  const source = fs.readFileSync(require.resolve("../index.js"), "utf8");
  const start = source.indexOf("exports.aiSubscriptionPurchaseGate = onCall("), end = source.indexOf("\n});", start) + 4;
  let options, dispatched = 0;
  const context = {exports: {}, onCall: (config, handler) => { options = config; return handler; },
    assertCallableSecurity: async () => { throw new HttpsError("failed-precondition", "App Check"); },
    subscriptionPurchase: {handle: () => { dispatched++; }}};
  vm.runInNewContext(source.slice(start, end), context);
  assert.equal(options.enforceAppCheck, true); assert.equal(options.maxInstances, 3);
  await assert.rejects(context.exports.aiSubscriptionPurchaseGate({auth: {uid: "A"}, data: {action: "reserve"}}), {code: "failed-precondition"});
  assert.equal(dispatched, 0);
});
test("inspection is own-account, read-only, durable and never returns private checkout or receipt data", async () => {
  const {gate, handle, db} = harness(), value = intent(); await gate.reserve(value);
  db.data.set("aiSubscriptionPurchaseGates/A", {...db.data.get("aiSubscriptionPurchaseGates/A"), createdAtMs: 1,
    checkout: {sessionId: "private", checkoutUrl: "https://private.invalid"}, purchaseToken: "never-return"});
  const before = structuredClone([...db.data]);
  const result = await handle({auth: {uid: "A"}, data: {action: "inspect", accountID: "A"}});
  assert.deepEqual(result, {accountID: "A", admission: {status: "reserved", provider: "app_store", productID: value.productID,
    requestID: value.requestID, plan: "creator", period: "yearly"}});
  assert.deepEqual([...db.data], before);
  await assert.rejects(handle({auth: {uid: "B"}, data: {action: "inspect", accountID: "A"}}), {code: "failed-precondition"});
});
test("fresh or canceled admission is not an entitlement, and malformed/missing/deleting accounts fail closed", async () => {
  const {handle, db} = harness();
  const request = {auth: {uid: "A"}, data: {action: "inspect", accountID: "A"}};
  assert.deepEqual(await handle(request), {accountID: "A", admission: null});
  db.data.set("aiSubscriptionPurchaseGates/A", {...intent(), status: "canceled"});
  assert.equal((await handle(request)).admission.status, "canceled");
  db.data.set("aiSubscriptionPurchaseGates/A", {status: "mystery"});
  await assert.rejects(handle(request), {code: "failed-precondition"});
  db.data.set("accountCommerceLifecycle/A", {status: "deleting"});
  await assert.rejects(handle(request), {code: "failed-precondition"});
  db.data.delete("accountCommerceLifecycle/A"); db.data.delete("users/A");
  await assert.rejects(handle(request), {code: "not-found"});
});
