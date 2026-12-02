"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const {memoryFirestore} = require("./helpers/chat-memory-firestore");
const {initial, receipt, fixture, NOW} = require("./helpers/apple-native-fixtures");
const {resolveAppStoreSubscriptionState} = require("../src/payments/app-store-subscriptions");
function harness(extra = {}) { return fixture(memoryFirestore({...initial(), ...extra})); }
test("verified Apple receipt atomically projects profile, canonical entitlement, event and admission", async () => {
  const f = harness(); await f.store.apply({uid: "A", state: receipt()});
  assert.equal(f.db.data.get("users/A").aiSubscriptionStatus, "active");
  assert.equal(f.db.data.get("users/A/entitlements/ai").provider, "app_store");
  assert.equal(f.db.data.get("aiSubscriptionPurchaseGates/A").status, "confirmed");
  assert.equal([...f.db.data.keys()].filter(key => key.startsWith("users/A/entitlementEvents/")).length, 1);
});
test("duplicate and newer same-finance proof preserve individual quotas", async () => {
  const f = harness(); await f.store.apply({uid: "A", state: receipt()});
  f.db.data.get("users/A").aiTextRequestsPerDay = 7;
  assert.equal((await f.store.apply({uid: "A", state: receipt()})).duplicated, true);
  await f.store.apply({uid: "A", state: receipt({signedAtEpochMillis: NOW-100})});
  assert.equal(f.db.data.get("users/A").aiTextRequestsPerDay, 7);
  assert.equal(f.db.data.get("users/A/entitlements/ai").appleSignedAtEpochMillis, NOW-100);
});
test("empty client entitlements cannot revoke existing Apple access", async () => {
  const f = harness(); await f.store.apply({uid: "A", state: receipt()}); const before = structuredClone([...f.db.data]);
  await assert.rejects(f.store.apply({uid: "A", state: {status: "inactive"}}), {code: "failed-precondition"});
  assert.deepEqual([...f.db.data], before);
  assert.deepEqual(await harness().store.apply({uid: "A", state: {status: "inactive"}}), {ignored: true});
});
test("fresh role, deletion, catalog and cross-provider checks run inside the commit", async () => {
  for (const extra of [{"users/A": {role: "owner"}}, {"accountCommerceLifecycle/A": {status: "deleting"}},
    {"appConfig/paymentMethods": {}}, {"users/A": {role: "user", aiSubscriptionProvider: "stripe", aiSubscriptionStatus: "active"}},
    {"aiSubscriptionPurchaseGates/A": {status: "reserved", provider: "play_store", productID: "play.creator.month"}}]) {
    const f = harness(extra); const before = structuredClone([...f.db.data]);
    await assert.rejects(f.store.apply({uid: "A", state: receipt()})); assert.deepEqual([...f.db.data], before);
  }
});
test("explicit new Apple admission can replace closed foreign provider, never active/pending foreign state", async () => {
  const f = harness({"users/A": {role: "user", aiSubscriptionProvider: "stripe", aiSubscriptionStatus: "expired", aiSubscriptionCurrentPeriodEndEpochSeconds: 1},
    "users/A/entitlements/ai": {provider: "stripe", status: "expired", periodEndEpochSeconds: 1}});
  await f.store.apply({uid: "A", state: receipt()}); assert.equal(f.db.data.get("users/A").aiSubscriptionProvider, "app_store");
});
test("late expired or older signed receipts cannot overwrite a newer period or revocation", async () => {
  const f = harness(); await f.store.apply({uid: "A", state: receipt()});
  for (const change of [{status: "expired", currentPeriodEndEpochSeconds: 1}, {signedAtEpochMillis: NOW-2000}])
    await assert.rejects(f.store.apply({uid: "A", state: receipt(change)}), {code: "failed-precondition"});
  await f.store.apply({uid: "A", state: receipt({status: "canceled", signedAtEpochMillis: NOW-100})});
  await assert.rejects(f.store.apply({uid: "A", state: receipt()}), {code: "failed-precondition"});
  assert.equal(f.db.data.get("users/A/entitlements/ai").status, "canceled");
});
test("failed canonical construction cannot leave a profile grant or confirmed admission", async () => {
  const db = memoryFirestore(initial()), f = fixture(db, {canonicalPayload: () => { throw Error("simulated projection failure"); }});
  await assert.rejects(f.store.apply({uid: "A", state: receipt()}), /projection failure/);
  assert.equal(db.data.get("users/A").quotaPlan, "free"); assert.equal(db.data.get("aiSubscriptionPurchaseGates/A").status, "reserved");
  assert.equal(db.data.has("users/A/entitlements/ai"), false);
});
test("resolver preserves signed freshness and skips upgraded transactions when selecting active access", () => {
  const tx = (productId, change = {}) => ({plan: "creator", environment: "Production", payload: {productId,
    transactionId: productId, originalTransactionId: "original", signedDate: NOW-500, purchaseDate: NOW-1000, expiresDate: NOW+86400000, ...change}});
  const result = resolveAppStoreSubscriptionState([tx("old-year", {isUpgraded: true, expiresDate: NOW+31536000000}), tx("current-month")], NOW);
  assert.equal(result.productId, "current-month"); assert.equal(result.signedAtEpochMillis, NOW-500);
});
test("a newer signed revocation beats an old active copy of the same Apple transaction in either batch order", () => {
  const old = {plan: "creator", environment: "Production", payload: {productId: "ios.creator.month", transactionId: "same-local-tx",
    originalTransactionId: "same-original", signedDate: NOW-1000, purchaseDate: NOW-2000, expiresDate: NOW+86400000}};
  const revoked = {...old, payload: {...old.payload, signedDate: NOW-100, revocationDate: NOW-200}};
  for (const entries of [[old, revoked], [revoked, old]]) {
    const state = resolveAppStoreSubscriptionState(entries, NOW);
    assert.equal(state.status, "canceled"); assert.equal(state.signedAtEpochMillis, NOW-100);
  }
});
