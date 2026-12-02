"use strict";
// Evaluate only the three export expressions, never initialize the live composition root.
const test = require("node:test"), assert = require("node:assert/strict");
const fs = require("node:fs"), path = require("node:path"), vm = require("node:vm");
const {memoryFirestore} = require("./helpers/chat-memory-firestore");
const {fixture, request, paths, PRODUCT} = require("./helpers/merch-checkout-fixtures");
const {createSubscriptionPurchaseHandlers} = require("../src/payments/subscription-purchase-exports");
const {settings, dependencies, intent} = require("./helpers/subscription-purchase-fixtures");
function composition({rejectAppCheck = false} = {}) {
  const db = memoryFirestore({[paths().product]: PRODUCT, "users/A": {role: "user", aiAccessEnabled: true},
    "appConfig/paymentMethods": settings});
  const f = fixture(db), subscriptionPurchase = createSubscriptionPurchaseHandlers(dependencies(db));
  const source = fs.readFileSync(path.join(__dirname, "../index.js"), "utf8");
  const start = source.indexOf("exports.startMerchCheckoutV2 = onCall(");
  const end = source.indexOf("exports.startAiSubscriptionCheckout = onCall(", start);
  assert.ok(start >= 0 && end > start);
  const options = [], stripeSecretKey = {name: "fake-secret-handle"};
  const context = {exports: {}, merchCheckoutHandlers: f.handlers, stripeSecretKey, subscriptionPurchase,
    assertCallableSecurity: async (call, name) => {
      assert.equal(name, "aiSubscriptionPurchaseGate");
      if (rejectAppCheck || !call.app) throw Error("simulated App Check rejection");
    }, onCall: (config, handler) => { options.push(config); return handler; }};
  vm.runInNewContext(source.slice(start, end), context);
  return {...f, subscriptionPurchase, endpoints: context.exports, options, stripeSecretKey};
}
test("three callable exports retain region, strict App Check, bounded runtime and scoped secrets", () => {
  const f = composition();
  assert.deepEqual(Object.keys(f.endpoints), ["startMerchCheckoutV2", "recoverMerchCheckoutRequest", "aiSubscriptionPurchaseGate"]);
  for (const config of f.options) {
    assert.equal(config.region, "us-central1"); assert.equal(config.enforceAppCheck, true);
    assert.equal(config.maxInstances, 3); assert.equal(config.timeoutSeconds, 60);
  }
  for (const config of f.options.slice(0, 2)) assert.equal(config.secrets[0], f.stripeSecretKey);
  assert.equal(f.options[2].secrets, undefined);
});
test("wired callable handlers execute checkout and recovery on the same journal", async () => {
  const f = composition(), result = await f.endpoints.startMerchCheckoutV2(request());
  assert.deepEqual(await f.endpoints.recoverMerchCheckoutRequest(request()), {found: true, ...result});
  assert.equal(f.state.calls.length, 1);
});
test("wired subscription handler binds admission/recovery to the authenticated account", async () => {
  const f = composition(), value = intent();
  const call = {app: {}, auth: {uid: "A"}, data: {...value, action: "reserve", accountID: "A"}};
  assert.equal((await f.endpoints.aiSubscriptionPurchaseGate(call)).launchAllowed, true);
  const result = await f.endpoints.aiSubscriptionPurchaseGate({...call, data: {accountID: "A", action: "inspect"}});
  assert.equal(result.admission.requestID, value.requestID);
  await assert.rejects(f.endpoints.aiSubscriptionPurchaseGate({...call, auth: {uid: "B"}}), {code: "failed-precondition"});
  assert.equal(f.db.data.has("users/A/entitlements/ai"), false);
});
test("subscription wrapper rejects before the handler can read or mutate private state", async () => {
  const f = composition({rejectAppCheck: true});
  await assert.rejects(f.endpoints.aiSubscriptionPurchaseGate({app: {}, auth: {uid: "A"}, data: {accountID: "A", action: "reserve"}}),
    /App Check rejection/);
  assert.equal(f.db.data.has("aiSubscriptionPurchaseGates/A"), false);
});
