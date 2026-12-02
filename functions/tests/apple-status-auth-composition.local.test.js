"use strict";
// Evaluate the actual root binding + callable only; no Firebase root or genuine credentials/provider calls.
const test = require("node:test"), assert = require("node:assert/strict"), fs = require("node:fs"), vm = require("node:vm");
const {createAppleCurrentStatusSync} = require("../src/payments/apple-current-status-sync");
const {createAuthenticatedAppleStatusReader} = require("../src/payments/apple-status-source");
const {createDeterministicAppAccountToken} = require("../src/payments/app-store-subscriptions");
const {memoryFirestore} = require("./helpers/chat-memory-firestore"), native = require("./helpers/apple-native-fixtures");
const current = require("./helpers/apple-current-fixtures"), {settings} = require("./helpers/subscription-purchase-fixtures");
const {credential, inspect} = require("./helpers/apple-status-auth-fixtures");
function compose({credentialMode = "valid", httpStatus = 200, changeRole = false} = {}) {
  const f = native.fixture(memoryFirestore(native.initial())), calls = {read: 0, fetch: 0, signed: false};
  const HttpsError = f.ports.HttpsError, handle = {value() {
    calls.read++;
    if (credentialMode === "missing") return undefined;
    return credential(credentialMode === "disabled" ? {enabled: false} : credentialMode === "foreign" ? {bundleId: "foreign.bundle"} : {});
  }};
  const context = {exports: {}, HttpsError,
    createAppleCurrentStatusSync: options => createAppleCurrentStatusSync({...options, now: () => current.NOW}),
    createAuthenticatedAppleStatusReader: options => createAuthenticatedAppleStatusReader({...options, now: () => current.NOW,
      fetchImpl: async (url, options) => {
        calls.fetch++; calls.signed = inspect(options.headers.Authorization.slice(7)).valid;
        assert.equal(url, "https://api.storekit.apple.com/inApps/v1/subscriptions/local-original-1");
        if (changeRole) f.db.data.get("users/A").role = "owner";
        return new Response(JSON.stringify(current.response()), {status: httpStatus});
      }}), createDeterministicAppAccountToken,
    verifyAppStoreStatusPayload: async args => args.kind === "transaction" ? current.transaction() : current.renewal(),
    onCall: (options, handler) => {
      assert.equal(options.enforceAppCheck, true); assert.equal(options.maxInstances, 3);
      assert.equal(options.timeoutSeconds, 60); assert.equal(options.secrets.length, 1); assert.equal(options.secrets[0], handle);
      return handler;
    }, assertCallableSecurity: async call => {if (!call.app) throw new HttpsError("failed-precondition", "App Check");},
    assertAccountWritesAllowed: async () => {}, assertAuthenticatedUser: auth => {
      if (!auth?.uid) throw new HttpsError("unauthenticated", "sign in"); return auth.uid;
    }, loadUserData: async () => structuredClone(f.db.data.get("users/A")), buildUserProfile: value => value,
    USER_ROLES: {owner: "owner"}, loadPaymentMethodSettings: async () => settings, IOS_APP_BUNDLE_ID: current.BUNDLE,
    buildIosAiSubscriptionProductMap: () => ({"ios.creator.month": "creator"}), hasConfiguredAiPlanProductMapping: () => true,
    resolveIosAiAppAppleId: () => current.APP_ID, resolveUserRole: role => role, isAiSubscriptionStatusActive: value => value === "active",
    decodeAppStoreTransactions: async () => ({receivedTransactionCount: 1, decodedTransactions: [{environment: "Production", payload: current.transaction()}]}),
    loadCanonicalAiEntitlement: async () => f.db.data.get("users/A/entitlements/ai"), appleNativeStore: f.store,
    nonEmptyString: value => typeof value === "string" && value.trim() ? value.trim() : null,
    inferAnnualFromProductId: () => false, persistVerifiedMembershipMirrorEvent: async () => {}, logger: {info() {}, error() {}}};
  const source = fs.readFileSync(require.resolve("../index.js"), "utf8"), bindingStart = source.indexOf("const appleCurrentStatusSync ="),
    bindingEnd = source.indexOf("const registerVerifiedPlayAccount =", bindingStart), start = source.indexOf("exports.syncIosAiSubscriptionStatus = onCall("),
    end = source.indexOf("exports.confirmMerchOrderPayment =", start);
  assert.ok(bindingStart > 0 && bindingEnd > bindingStart && end > start); vm.createContext(context);
  // appleStatusCredentials is deliberately undefined until AFTER root initialization, like a later const declaration.
  vm.runInContext(source.slice(bindingStart, bindingEnd), context); assert.equal(calls.read+calls.fetch, 0);
  context.appleStatusCredentials = handle; vm.runInContext(source.slice(start, end), context);
  return {...f, calls, handler: context.exports.syncIosAiSubscriptionStatus};
}
const call = () => ({app: {}, auth: {uid: "A"}, data: {signedTransactions: ["simulated-receipt-only"]}});
test("actual root lazy secret binding signs before fake HTTP and atomically reconciles the response", async () => {
  const f = compose(), result = await f.handler(call());
  assert.equal(result.status, "active"); assert.equal(f.calls.signed, true); assert.equal(f.calls.read, 1); assert.equal(f.calls.fetch, 1);
  assert.equal(f.db.data.get("aiSubscriptionPurchaseGates/A").status, "confirmed");
});
for (const credentialMode of ["missing", "disabled", "foreign"]) test(`actual root ${credentialMode} credentials cannot be replaced from client data`, async () => {
  const f = compose({credentialMode}), before = structuredClone([...f.db.data]), request = call();
  request.data.appleStatusCredentials = credential(); request.data.token = "client-supplied-token";
  await assert.rejects(f.handler(request), {code: "unavailable"});
  assert.equal(f.calls.fetch, 0); assert.deepEqual([...f.db.data], before);
});
test("actual root enforces App Check/auth before loading the credential", async () => {
  for (const change of [{app: null}, {auth: null}]) {
    const f = compose(); await assert.rejects(f.handler({...call(), ...change})); assert.equal(f.calls.read+f.calls.fetch, 0);
  }
});
test("actual root API rejection and a role change during authenticated IO cannot grant access", async () => {
  for (const options of [{httpStatus: 401}, {changeRole: true}]) {
    const f = compose(options); await assert.rejects(f.handler(call()));
    assert.equal(f.db.data.has("users/A/entitlements/ai"), false);
    assert.equal(f.db.data.get("aiSubscriptionPurchaseGates/A").status, "reserved");
  }
});
