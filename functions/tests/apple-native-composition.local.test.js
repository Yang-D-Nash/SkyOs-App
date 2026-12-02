"use strict";
// Actual callable expression and real store/resolver; receipt verification is deliberately simulated.
const test = require("node:test"), assert = require("node:assert/strict"), fs = require("node:fs"), vm = require("node:vm");
const {memoryFirestore} = require("./helpers/chat-memory-firestore");
const {initial, fixture, NOW} = require("./helpers/apple-native-fixtures");
const {settings} = require("./helpers/subscription-purchase-fixtures");
const {decodeAppStoreTransactions} = require("../src/payments/app-store-subscriptions");
const {boundedAppleReceiptBatch} = require("../src/payments/apple-receipt-batch");
const current = require("./helpers/apple-current-fixtures");
function compose({changeBeforeApply = false} = {}) {
  const db = memoryFirestore(initial()), f = fixture(db), calls = {verify: 0}, HttpsError = f.ports.HttpsError;
  const appleStatusCredentials = {name: "fake-apple-status-credential"};
  const context = {exports: {}, appleStatusCredentials,
    onCall: (options, handler) => { assert.equal(options.enforceAppCheck, true); assert.equal(options.secrets[0], appleStatusCredentials); return handler; },
    assertCallableSecurity: async r => { if (!r.app) throw new HttpsError("failed-precondition", "App Check"); },
    assertAccountWritesAllowed: async () => {}, assertAuthenticatedUser: auth => { if (!auth?.uid) throw new HttpsError("unauthenticated", "sign in"); return auth.uid; },
    HttpsError, loadUserData: async () => structuredClone(db.data.get("users/A")), buildUserProfile: value => value,
    USER_ROLES: {owner: "owner"}, loadPaymentMethodSettings: async () => settings, IOS_APP_BUNDLE_ID: "local.fake.bundle",
    buildIosAiSubscriptionProductMap: () => ({"ios.creator.month": "creator"}), hasConfiguredAiPlanProductMapping: () => true,
    resolveIosAiAppAppleId: () => 123, resolveUserRole: role => role, isAiSubscriptionStatusActive: value => value === "active",
    decodeAppStoreTransactions: async args => {
      calls.verify++; assert.equal(args.userId, "A"); assert.equal(args.enableOnlineChecks, false);
      return {receivedTransactionCount: 1, decodedTransactions: [{plan: "creator", environment: "Production", payload: {
        productId: "ios.creator.month", transactionId: "local-tx", originalTransactionId: "local-original",
        signedDate: NOW-500, purchaseDate: NOW-1000, expiresDate: NOW+86400000}}]};
    },
    appleCurrentStatusSync: current.fixture().sync, loadCanonicalAiEntitlement: async () => db.data.get("users/A/entitlements/ai"),
    appleNativeStore: {apply: async input => {
      if (changeBeforeApply) db.data.get("users/A").role = "owner";
      return f.store.apply(input);
    }}, nonEmptyString: value => typeof value === "string" && value.trim() ? value.trim() : null,
    inferAnnualFromProductId: () => false, persistVerifiedMembershipMirrorEvent: async () => {}, logger: {info() {}, error() {}}};
  const source = fs.readFileSync(require.resolve("../index.js"), "utf8"), start = source.indexOf("exports.syncIosAiSubscriptionStatus = onCall("),
    end = source.indexOf("exports.confirmMerchOrderPayment =", start);
  vm.runInNewContext(source.slice(start, end), context);
  return {...f, calls, handler: context.exports.syncIosAiSubscriptionStatus};
}
test("actual Apple callable reaches the atomic store only after verified account-bound receipt resolution", async () => {
  const f = compose(), result = await f.handler({app: {}, auth: {uid: "A"}, data: {signedTransactions: ["simulated-only"]}});
  assert.equal(result.status, "active"); assert.equal(f.calls.verify, 1);
  assert.equal(f.db.data.get("aiSubscriptionPurchaseGates/A").status, "confirmed");
});
test("actual Apple callable rejects a role change while receipt verification was in flight", async () => {
  const f = compose({changeBeforeApply: true});
  await assert.rejects(f.handler({app: {}, auth: {uid: "A"}, data: {signedTransactions: ["simulated-only"]}}), {code: "failed-precondition"});
  assert.equal(f.db.data.has("users/A/entitlements/ai"), false);
});
test("client-supplied current status is ignored; actual callable uses only the injected server response", async () => {
  const f = compose(); const result = await f.handler({app: {}, auth: {uid: "A"}, data: {signedTransactions: ["simulated-only"],
    currentStatus: "canceled", statusResponse: {status: 5}, currentStatusProof: {source: "app_store_server_api"}}});
  assert.equal(result.status, "active"); assert.equal(f.db.data.get("users/A/entitlements/ai").appleStatusCode, 1);
});
test("Apple receipt batches reject count/size/type before any certificate or provider work", async () => {
  assert.deepEqual(boundedAppleReceiptBatch([]), []);
  for (const batch of [Array(65).fill("fake"), ["a".repeat(16385)], Array(64).fill("a".repeat(8192)), [123], [""]]) {
    await assert.rejects(decodeAppStoreTransactions({signedTransactions: batch, userId: "A", productIdToPlan: {}}));
  }
});
