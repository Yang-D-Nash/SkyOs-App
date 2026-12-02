"use strict";
const test = require("node:test"), assert = require("node:assert/strict"), crypto = require("node:crypto");
const {createAppleStatusTokenSupplier} = require("../src/payments/apple-status-auth");
const {createAuthenticatedAppleStatusReader} = require("../src/payments/apple-status-source");
const {createAppleCurrentStatusSync} = require("../src/payments/apple-current-status-sync");
const {createDeterministicAppAccountToken} = require("../src/payments/app-store-subscriptions");
const {credential, inspect} = require("./helpers/apple-status-auth-fixtures");
const current = require("./helpers/apple-current-fixtures");
const {memoryFirestore} = require("./helpers/chat-memory-firestore"), native = require("./helpers/apple-native-fixtures");
const scope = () => ({environment: "Production", bundleId: current.BUNDLE, appAppleId: current.APP_ID});
const supplier = (raw = credential(), now = () => current.NOW) => createAppleStatusTokenSupplier({readCredential: async () => raw, now});
test("server token is real ES256/P1363 with exact Apple audience, bundle, issuer and five-minute TTL", async () => {
  const result = inspect(await supplier()(scope()));
  assert.equal(result.valid, true); assert.equal(result.signatureBytes, 64);
  assert.deepEqual(result.header, {alg: "ES256", kid: "LOCALKEY01", typ: "JWT"});
  assert.deepEqual(result.claims, {iss: "11111111-2222-4333-8444-555555555555", iat: current.NOW/1000,
    exp: current.NOW/1000+300, aud: "appstoreconnect-v1", bid: current.BUNDLE});
});
test("initialization is lazy; every request rereads the supplied credential and signs a fresh token", async () => {
  let reads = 0, millis = current.NOW; const getToken = createAppleStatusTokenSupplier({readCredential: () => {reads++; return credential();}, now: () => millis});
  assert.equal(reads, 0); const a = await getToken(scope()); millis += 1000; const b = await getToken(scope());
  assert.equal(reads, 2); assert.equal(inspect(a).valid && inspect(b).valid, true); assert.equal(a === b, false);
  assert.equal(inspect(b).claims.iat, inspect(a).claims.iat+1);
});
test("credential rotation and disablement are honored without an extra application credential/token cache", async () => {
  let raw = credential(); const getToken = createAppleStatusTokenSupplier({readCredential: () => raw, now: () => current.NOW});
  assert.equal(inspect(await getToken(scope())).valid, true);
  const rotated = crypto.generateKeyPairSync("ec", {namedCurve: "prime256v1"});
  raw = credential({keyId: "LOCALKEY02", privateKeyPEM: rotated.privateKey.export({type: "pkcs8", format: "pem"})});
  const token = await getToken(scope()); assert.equal(inspect(token, rotated.publicKey).valid, true);
  assert.equal(inspect(token).valid, false); assert.equal(inspect(token, rotated.publicKey).header.kid, "LOCALKEY02");
  raw = JSON.stringify({schemaVersion: 1, enabled: false}); await assert.rejects(getToken(scope()), {reason: "apple_status_auth_disabled"});
});
for (const [label, change] of [["disabled", {enabled: false}], ["string enablement", {enabled: "true"}],
  ["wrong schema", {schemaVersion: 2}], ["Finance purpose", {purpose: "app_store_connect_finance"}],
  ["foreign bundle", {bundleId: "foreign.bundle"}], ["foreign app ID", {appAppleId: 456}],
  ["string app ID", {appAppleId: String(current.APP_ID)}], ["wrong environment", {environment: "Sandbox"}],
  ["bad key ID", {keyId: "../UNSAFE"}], ["bad issuer", {issuerId: "wrong"}],
  ["missing PEM", {privateKeyPEM: null}], ["invalid PEM", {privateKeyPEM: "PRIVATE_MATERIAL_MUST_NOT_APPEAR"}],
  ["unapproved endpoint override", {baseURL: "https://foreign"}]]) test(`credential rejects ${label}`, async () => {
  await assert.rejects(supplier(credential(change))(scope()));
});
for (const [name, raw] of [["missing", undefined], ["object instead of string", {}], ["malformed JSON", "{PRIVATE_MATERIAL_MUST_NOT_APPEAR"],
  ["oversized", "x".repeat(16385)], ["array", "[]"], ["null", "null"]]) test(`rejects ${name} secret with redacted errors`, async () => {
  const getToken = createAppleStatusTokenSupplier({readCredential: () => raw});
  await assert.rejects(getToken(scope()), error => {
    assert.equal(JSON.stringify({message: error.message, cause: error.cause}).includes("PRIVATE_MATERIAL_MUST_NOT_APPEAR"), false);
    assert.match(error.reason, /^apple_status_auth_/); return true;
  });
});
for (const [kind, options] of [["ec", {namedCurve: "secp384r1"}], ["rsa", {modulusLength: 1024}], ["ed25519", {}]])
  test(`${kind} non-P256 key is rejected; no algorithm downgrade`, async () => {
    const key = crypto.generateKeyPairSync(kind, options).privateKey.export({type: "pkcs8", format: "pem"});
    await assert.rejects(supplier(credential({privateKeyPEM: key}))(scope()), {reason: "apple_status_auth_key_invalid"});
  });
test("wrong scope, clock and already-aborted request do not load credentials", async () => {
  let reads = 0; const getToken = createAppleStatusTokenSupplier({readCredential: () => {reads++; return credential();}, now: () => current.NOW});
  for (const change of [{environment: "foreign"}, {bundleId: "bad\nbundle"}, {appAppleId: 0}]) await assert.rejects(getToken({...scope(), ...change}));
  const controller = new AbortController(); controller.abort(); await assert.rejects(getToken({...scope(), signal: controller.signal}));
  const badClock = createAppleStatusTokenSupplier({readCredential: () => {reads++; return credential();}, now: () => NaN});
  await assert.rejects(badClock(scope()), {reason: "apple_status_auth_clock_invalid"}); assert.equal(reads, 0);
});
test("cancellation while credential loading prevents signing/fetching after the caller has timed out", async () => {
  let finish, fetches = 0; const pending = new Promise(resolve => {finish = resolve;});
  const reader = createAuthenticatedAppleStatusReader({readCredential: () => pending, now: () => current.NOW,
    fetchImpl: () => {fetches++; throw Error("must not fetch");}});
  const controller = new AbortController(), result = reader({...scope(), originalTransactionId: "local-original-1", signal: controller.signal});
  controller.abort(); finish(credential()); await assert.rejects(result); assert.equal(fetches, 0);
});
function pipeline({raw = credential(), statusCode = 200, body = current.response(), t = current.transaction(), r = current.renewal()} = {}) {
  const calls = {credentials: 0, fetches: 0, validToken: false};
  const reader = createAuthenticatedAppleStatusReader({readCredential: () => {calls.credentials++; return raw;}, now: () => current.NOW,
    fetchImpl: async (url, options) => {
      calls.fetches++; assert.equal(url.startsWith("https://api.storekit.apple.com/inApps/v1/subscriptions/"), true);
      calls.validToken = inspect(options.headers.Authorization.slice(7)).valid;
      return new Response(JSON.stringify(body), {status: statusCode});
    }});
  const sync = createAppleCurrentStatusSync({readStatus: reader, now: () => current.NOW, appAccountToken: createDeterministicAppAccountToken,
    verifyPayload: async args => structuredClone(args.kind === "transaction" ? t : r)});
  return {sync, calls};
}
test("authenticated source -> simulated signed status -> actual atomic store, without provider IO", async () => {
  const p = pipeline(), f = native.fixture(memoryFirestore(native.initial()));
  assert.equal(p.calls.credentials+p.calls.fetches, 0);
  await f.store.apply({uid: "A", state: await p.sync.resolve(current.request())});
  assert.equal(p.calls.credentials, 1); assert.equal(p.calls.fetches, 1); assert.equal(p.calls.validToken, true);
  assert.equal(f.db.data.get("users/A/entitlements/ai").status, "active");
  assert.equal(f.db.data.get("aiSubscriptionPurchaseGates/A").status, "confirmed");
});
test("disabled, absent or wrong-scope server credentials never fetch or write a grant", async () => {
  for (const raw of [undefined, JSON.stringify({schemaVersion: 1, enabled: false}), credential({bundleId: "foreign.bundle"})]) {
    const p = pipeline({raw}), f = native.fixture(memoryFirestore(native.initial())), before = structuredClone([...f.db.data]);
    // Explicit undefined exercises the missing secret rather than pipeline's default fixture.
    const source = raw === undefined ? createAuthenticatedAppleStatusReader({readCredential: () => undefined,
      fetchImpl: () => {throw Error("must not fetch");}}) : null;
    const sync = source ? createAppleCurrentStatusSync({readStatus: source, appAccountToken: createDeterministicAppAccountToken}) : p.sync;
    await assert.rejects(async () => f.store.apply({uid: "A", state: await sync.resolve(current.request())}));
    assert.equal(p.calls.fetches, 0); assert.deepEqual([...f.db.data], before);
  }
});
for (const statusCode of [401, 403, 404, 429, 500]) test(`authenticated HTTP ${statusCode} neither retries nor revokes existing access`, async () => {
  const f = native.fixture(memoryFirestore(native.initial())), ok = pipeline();
  await f.store.apply({uid: "A", state: await ok.sync.resolve(current.request())});
  const before = structuredClone([...f.db.data]), p = pipeline({statusCode});
  await assert.rejects(async () => f.store.apply({uid: "A", state: await p.sync.resolve(current.request())}));
  assert.equal(p.calls.fetches, 1); assert.deepEqual([...f.db.data], before);
});
test("a Sandbox credential cannot enable Sandbox; approved isolated policy uses only the Sandbox host", async () => {
  let reads = 0, fetches = 0; const body = current.response(); body.environment = "Sandbox";
  const reader = createAuthenticatedAppleStatusReader({readCredential: () => {reads++; return credential({environment: "Sandbox"});},
    now: () => current.NOW, fetchImpl: async (url, options) => {
      fetches++; assert.equal(url.startsWith("https://api.storekit-sandbox.apple.com/inApps/v1/subscriptions/"), true);
      assert.equal(inspect(options.headers.Authorization.slice(7)).valid, true); return new Response(JSON.stringify(body));
    }});
  const deps = {readStatus: reader, now: () => current.NOW, appAccountToken: createDeterministicAppAccountToken,
    verifyPayload: async args => args.kind === "transaction" ? current.transaction({environment: "Sandbox"}) : current.renewal({environment: "Sandbox"})};
  const request = current.request({decodedTransactions: [{environment: "Sandbox", payload: current.transaction()}]});
  await assert.rejects(createAppleCurrentStatusSync(deps).resolve(request), {reason: "apple_status_environment_not_approved"});
  assert.equal(reads+fetches, 0);
  const state = await createAppleCurrentStatusSync({...deps, allowSandbox: true}).resolve(request);
  assert.equal(state.environment, "Sandbox"); assert.equal(state.paidAiPeriod, null); assert.equal(fetches, 1);
});
