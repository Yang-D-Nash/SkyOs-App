"use strict";
const test = require("node:test"), assert = require("node:assert/strict"), crypto = require("node:crypto");
const {assertGoogleSubscriptionAccount} = require("../src/payments/native-subscription-account");
const fs = require("node:fs"), vm = require("node:vm");
const hash = value => crypto.createHash("sha256").update(value).digest("hex");
const errorFactory = (code, message) => Object.assign(new Error(message), {code});
const purchase = uid => ({externalAccountIdentifiers: {obfuscatedExternalAccountId: hash(uid)}});
test("verified account hash accepts only the exact Firebase UID", () => {
  assert.doesNotThrow(() => assertGoogleSubscriptionAccount({uid: "account-a", purchase: purchase("account-a"), errorFactory}));
  for (const uid of ["account-b", "ACCOUNT-A", " account-a"]) assert.throws(() => assertGoogleSubscriptionAccount({uid, purchase: purchase("account-a"), errorFactory}), {code: "permission-denied"});
});
test("legacy, empty and malformed claims require review rather than automatic entitlement", () => {
  for (const value of [undefined, null, "", "account-a", 123, "a".repeat(63), "A".repeat(64)]) {
    assert.throws(() => assertGoogleSubscriptionAccount({uid: "account-a", purchase: {externalAccountIdentifiers: {obfuscatedExternalAccountId: value}}, errorFactory}), {code: "failed-precondition"});
  }
  assert.throws(() => assertGoogleSubscriptionAccount({uid: "account-a", purchase: {}, errorFactory}), {code: "failed-precondition"});
});
test("unauthenticated input never reaches an ownership grant", () => {
  for (const uid of [undefined, null, "", 123]) assert.throws(() => assertGoogleSubscriptionAccount({uid, purchase: purchase("account-a"), errorFactory}), {code: "unauthenticated"});
});

function nativePrelude(name, verified) {
  const source = fs.readFileSync(require.resolve("../index.js"), "utf8");
  const start = source.indexOf(`exports.${name} = onCall(`), end = source.indexOf("\n});", start) + 4;
  assert.ok(start >= 0 && end > start);
  const calls = [];
  class LocalError extends Error { constructor(code, message) { super(message); this.code = code; } }
  const stop = () => { throw new LocalError("stopped_before_mutation", "Simulated verification boundary"); };
  const appleStatusCredentials = {value: () => {calls.push("credential-read"); stop();}};
  const context = {
    exports: {}, appleStatusCredentials, onCall: (options, handler) => {
      if (name === "syncIosAiSubscriptionStatus") assert.equal(options.secrets[0], appleStatusCredentials);
      else assert.equal(Boolean(options.secrets?.includes(appleStatusCredentials)), false);
      return handler;
    }, HttpsError: LocalError,
    assertCallableSecurity: async request => { calls.push("app-check"); if (!request.app) throw new LocalError("failed-precondition", "App Check"); },
    assertAccountWritesAllowed: async () => { calls.push("lifecycle"); },
    assertAuthenticatedUser: auth => { if (!auth?.uid) throw new LocalError("unauthenticated", "No account"); return auth.uid; },
    loadUserData: async () => ({role: "user"}), loadPaymentMethodSettings: async () => ({aiSubscriptions: {enabled: false}}),
    buildAndroidAiSubscriptionProductMap: () => ({creator: "creator", studio: "studio"}),
    buildIosAiSubscriptionProductMap: () => ({creator: "creator", studio: "studio"}),
    hasConfiguredAiPlanProductMapping: () => true, resolveIosAiAppAppleId: () => "12345",
    nonEmptyString: value => typeof value === "string" && value.trim() ? value.trim() : null,
    fetchGooglePlaySubscriptionPurchase: async () => { calls.push("verified-play-response"); return verified; },
    assertGoogleSubscriptionAccount,
    resolveGooglePlaySubscriptionState: () => { calls.push("bound-account"); stop(); },
    buildUserProfile: () => ({role: "user"}), USER_ROLES: {owner: "owner"}, IOS_APP_BUNDLE_ID: "test.invalid",
    decodeAppStoreTransactions: async ({userId, signedTransactions}) => { assert.equal(userId, "account-a"); assert.equal(signedTransactions[0], "fake-jws"); calls.push("apple-verifier"); stop(); },
    logger: {error: () => {}},
  };
  vm.runInNewContext(source.slice(start, end), context);
  return {handler: context.exports[name], calls, context};
}
const request = () => ({app: {appId: "fake-app"}, auth: {uid: "account-a"}, data: {
  productId: "creator", purchaseToken: "fake-token", packageName: "test.invalid", signedTransactions: ["fake-jws"],
}});
test("paused Play sales still reach verified reconciliation, with binding before mutation", async () => {
  const fixture = nativePrelude("syncAndroidAiSubscriptionStatus", purchase("account-a"));
  await assert.rejects(fixture.handler(request()), {code: "stopped_before_mutation"});
  assert.deepEqual(fixture.calls, ["app-check", "lifecycle", "verified-play-response", "bound-account"]);
});
test("actual Play callable rejects foreign/legacy account before acknowledge or grant", async () => {
  for (const [verified, code] of [[purchase("account-b"), "permission-denied"], [{}, "failed-precondition"]]) {
    const fixture = nativePrelude("syncAndroidAiSubscriptionStatus", verified);
    await assert.rejects(fixture.handler(request()), {code});
    assert.equal(fixture.calls.includes("bound-account"), false);
  }
});
test("paused Apple sales still reach signed transaction verifier for this user", async () => {
  const fixture = nativePrelude("syncIosAiSubscriptionStatus", {});
  await assert.rejects(fixture.handler(request()), {code: "stopped_before_mutation"});
  assert.deepEqual(fixture.calls, ["app-check", "lifecycle", "apple-verifier"]);
});
test("both actual callables reject missing App Check before provider or profile IO", async () => {
  for (const name of ["syncAndroidAiSubscriptionStatus", "syncIosAiSubscriptionStatus"]) {
    const fixture = nativePrelude(name, purchase("account-a")); const value = request(); delete value.app;
    await assert.rejects(fixture.handler(value), {code: "failed-precondition"}); assert.deepEqual(fixture.calls, ["app-check"]);
  }
});
test("both paused native paths still require complete product mapping before provider IO", async () => {
  for (const name of ["syncAndroidAiSubscriptionStatus", "syncIosAiSubscriptionStatus"]) {
    const fixture = nativePrelude(name, purchase("account-a")); fixture.context.hasConfiguredAiPlanProductMapping = () => false;
    await assert.rejects(fixture.handler(request()), {code: "failed-precondition"}); assert.deepEqual(fixture.calls, ["app-check", "lifecycle"]);
  }
});
