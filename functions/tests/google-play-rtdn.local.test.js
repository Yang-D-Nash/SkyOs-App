"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const {memoryFirestore} = require("./helpers/chat-memory-firestore");
const f = require("./helpers/google-play-rtdn-fixtures");
const {createGooglePlayRtdnWorker} = require("../src/payments/google-play-rtdn-worker");
const {readRtdn} = require("../src/payments/google-play-rtdn-policy");
const {resolveGooglePlaySubscriptionState} = require("../src/payments/google-play-state");
const {createGooglePlayRtdnExports} = require("../src/payments/google-play-rtdn-exports");
const {createRtdnLedger} = require("../src/payments/google-play-rtdn-ledger");
const {createGooglePlayNativeStore} = require("../src/payments/google-play-native-store");
const {HttpsError} = require("firebase-functions/v2/https");
function harness(change = {}) {
  const db = memoryFirestore({...f.initial(), ...change}), io = f.deps(db);
  return {db, ...io, worker: createGooglePlayRtdnWorker(io.deps, f.config)};
}
test("default configuration exports nothing and cannot silently create a topic or billable trigger", () => {
  let creations = 0; const factory = () => { creations++; return {}; };
  assert.deepEqual(createGooglePlayRtdnExports({onMessagePublished: factory, deps: {}, env: {}}), {});
  assert.equal(creations, 0);
  assert.throws(() => createGooglePlayRtdnExports({onMessagePublished: factory, deps: {}, env: {SKYOS_ENABLE_PLAY_RTDN: "true"}}));
  assert.equal(creations, 0);
});
test("explicit opt-in creates only a bounded authenticated PubSub trigger, no public HTTP endpoint", () => {
  let options, handler;
  const result = createGooglePlayRtdnExports({onMessagePublished: (o, h) => { options = o; handler = h; return "local-descriptor"; }, deps: f.deps(memoryFirestore()).deps,
    env: {SKYOS_ENABLE_PLAY_RTDN: "true", SKYOS_PLAY_RTDN_PROJECT: "demo-skydown-catalog", SKYOS_PLAY_RTDN_TOPIC: "play-rtdn-local",
      SKYOS_PLAY_RTDN_SERVICE_ACCOUNT: "play-worker@demo-skydown-catalog.iam.gserviceaccount.com", SKYOS_PLAY_RTDN_DAILY_API_LIMIT: "60"}});
  assert.deepEqual(Object.keys(result), ["reconcileGooglePlayRtdn"]); assert.equal(typeof handler, "function");
  assert.equal(options.maxInstances, 1); assert.equal(options.concurrency, 1); assert.equal(options.minInstances, 0); assert.equal(options.retry, true);
});
test("paid completion acknowledges and atomically updates profile, canonical, event and matching admission", async () => {
  const {worker, db, calls} = harness();
  assert.equal((await worker(f.event())).status, "active");
  assert.deepEqual(calls, {fetch: 2, ack: 1});
  assert.equal(db.data.get("users/A").quotaPlan, "creator");
  assert.equal(db.data.get("users/A/entitlements/ai").status, "active");
  assert.equal(db.data.get("aiSubscriptionPurchaseGates/A").status, "confirmed");
  assert.equal(db.data.get("users/A/entitlements/ai").periodStartEpochSeconds, 0, "no invented paid AI budget start");
  assert.equal(db.data.get("users/A/entitlements/ai").policyRevision, null);
  assert.equal(JSON.stringify([...db.data]).includes(f.TOKEN), false, "raw token not persisted");
});
test("duplicate same message and process restart never acknowledge or grant twice", async () => {
  const {worker, db, calls, deps} = harness(); await worker(f.event());
  await worker(f.event()); await createGooglePlayRtdnWorker(deps, f.config)(f.event());
  assert.deepEqual(calls, {fetch: 2, ack: 1});
  assert.equal([...db.data.keys()].filter(k => k.includes("/entitlementEvents/")).length, 1);
});
test("notification type is only a wake-up: purchased notification with pending API state cannot grant or ACK", async () => {
  const {worker, db, calls, setPurchase} = harness(); setPurchase(f.purchase({subscriptionState: "SUBSCRIPTION_STATE_PENDING"}));
  assert.equal((await worker(f.event())).status, "pending"); assert.equal(calls.ack, 0);
  assert.equal(db.data.get("users/A").quotaPlan, "free"); assert.equal(db.data.has("users/A/entitlements/ai"), false);
  assert.equal(db.data.get("aiSubscriptionPurchaseGates/A").status, "reserved");
  setPurchase(f.purchase()); assert.equal((await worker(f.event("payment-completed"))).status, "active"); assert.equal(calls.ack, 1);
});
test("reordered old notification still fetches current Google state, not the notification's historic outcome", async () => {
  const {worker, db, calls} = harness(); await worker(f.event());
  const old = f.event("old-canceled-message", {eventTimeMillis: String(f.NOW - 300000), subscriptionNotification: {version: "1.0", notificationType: 3, purchaseToken: f.TOKEN}});
  assert.equal((await worker(old)).status, "active"); assert.equal(calls.ack, 1); assert.equal(db.data.get("users/A").aiSubscriptionStatus, "active");
});
for (const [name, change] of [
  ["missing account binding", {externalAccountIdentifiers: {}}], ["unknown hash", {externalAccountIdentifiers: {obfuscatedExternalAccountId: f.accountHash("missing")}}],
  ["unknown state with future expiry", {subscriptionState: "SOMETHING_NEW"}],
  ["unmapped item", {lineItems: [{productId: "unmapped", expiryTime: new Date(f.NOW + 10000).toISOString()}]}],
  ["ambiguous items", {lineItems: [...f.purchase().lineItems, ...f.purchase().lineItems]}],
  ["missing period", {lineItems: [{productId: "play.creator.month"}]}], ["unknown ack state", {acknowledgementState: "UNKNOWN"}],
]) test(`${name}: review, no grant and no acknowledge`, async () => {
  const {worker, db, calls, setPurchase} = harness(); setPurchase(f.purchase(change));
  assert.equal((await worker(f.event())).status, "review_required"); assert.equal(calls.ack, 0);
  assert.equal(db.data.get("users/A").quotaPlan, "free"); assert.equal(db.data.has("users/A/entitlements/ai"), false);
});
for (const [name, change] of [
  ["profile provider conflict", {"users/A": {role: "user", aiSubscriptionProvider: "app_store", aiSubscriptionStatus: "active"}}],
  ["canonical provider conflict", {"users/A/entitlements/ai": {provider: "stripe", status: "active"}}],
  ["missing account", {"users/A": undefined}], ["deletion", {"accountCommerceLifecycle/A": {status: "deleting"}}],
  ["managed role", {"users/A": {role: "owner"}}],
  ["unresolved old billing reference", {"users/A": {role: "user", aiSubscriptionStripeSubscriptionId: "sub_legacy"}}],
  ["unknown provider status", {"users/A": {role: "user", aiSubscriptionProvider: "play_store"}}],
]) test(`${name} cannot be overwritten or recreated`, async () => {
  const h = harness(change); if (name === "missing account") h.db.data.delete("users/A");
  const before = structuredClone(h.db.data.get("users/A"));
  assert.equal((await h.worker(f.event())).status, "review_required");
  assert.equal(h.calls.ack, 0); assert.deepEqual(h.db.data.get("users/A"), before); assert.equal(h.db.data.has("users/A/entitlements/ai") && name !== "canonical provider conflict", false);
});
test("ACK timeout with Google-confirmed acknowledgement is recoverable, not a second purchase or false failure", async () => {
  const h = harness(); let fetch = 0;
  h.deps.fetchPurchase = async () => { h.calls.fetch++; return f.purchase({acknowledgementState: ++fetch === 1 ? "ACKNOWLEDGEMENT_STATE_PENDING" : "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED"}); };
  h.deps.acknowledge = async () => { h.calls.ack++; throw new Error("ambiguous network timeout"); };
  assert.equal((await h.worker(f.event())).status, "active"); assert.equal(h.calls.ack, 1);
});
test("unconfirmed ACK cannot grant and retries stop after three attempts without persisting token/error payload", async () => {
  const h = harness(); h.deps.acknowledge = async () => { h.calls.ack++; throw new Error(`private URL token ${f.TOKEN}`); };
  await assert.rejects(h.worker(f.event())); await assert.rejects(h.worker(f.event()));
  assert.equal((await h.worker(f.event())).status, "review_required"); await h.worker(f.event());
  assert.equal(h.calls.ack, 3); assert.equal(h.db.data.get("users/A").quotaPlan, "free"); assert.equal(JSON.stringify([...h.db.data]).includes(f.TOKEN), false);
});
test("billing/profile changes during ACK cannot be overwritten by a late response", async () => {
  const h = harness(); const ack = h.deps.acknowledge;
  h.deps.acknowledge = async value => { await ack(value); h.db.data.set("users/A", {role: "user", quotaPlan: "studio", aiSubscriptionProvider: "stripe", aiSubscriptionStatus: "active"}); };
  assert.equal((await h.worker(f.event())).status, "review_required"); assert.equal(h.db.data.get("users/A").quotaPlan, "studio");
  assert.equal(h.db.data.has("users/A/entitlements/ai"), false);
});
test("bounded daily API allowance stops provider calls and records review, not a free or canceled entitlement", async () => {
  const h = harness(); const worker = createGooglePlayRtdnWorker(h.deps, {...f.config, dailyApiLimit: 4});
  await worker(f.event()); const before = {...h.calls};
  assert.equal((await worker(f.event("second-event"))).status, "duplicate_or_review"); assert.deepEqual(h.calls, before);
  assert.equal(h.db.data.get("users/A").aiSubscriptionStatus, "active");
});
test("test, foreign topic/package, malformed and unsupported notifications never reach Google or private writes", async () => {
  const h = harness(); const baseline = structuredClone([...h.db.data]);
  for (const value of [f.event("test", {subscriptionNotification: undefined, testNotification: {version: "1.0"}}),
    {...f.event(), source: "//pubsub.googleapis.com/projects/foreign/topics/play"}, f.event("foreign", {packageName: "com.foreign.app"}),
    f.event("bad", {subscriptionNotification: {version: "1.0", notificationType: 999, purchaseToken: f.TOKEN}}),
    {...f.event(), data: {message: {messageId: "bad-json", data: "ew=="}}}]) await h.worker(value);
  assert.deepEqual(h.calls, {fetch: 0, ack: 0}); assert.deepEqual([...h.db.data], baseline);
});
test("lease expiry fences an old worker while preserving new worker state", async () => {
  const h = harness(), input = readRtdn(f.event(), f.config), ledger = createRtdnLedger(h.deps);
  const old = await ledger.claim(input); h.setTime(f.NOW + 180001); const next = await ledger.claim(input);
  await assert.rejects(ledger.finish(old, "active"));
  assert.equal(await ledger.fail(old, new Error("late")), "stale");
  assert.equal(h.db.data.get(`googlePlayRtdnTokens/${input.tokenID}`).fence, next.fence);
});
test("verified expiry of the exact bound token removes paid quota, never another token or provider", async () => {
  const h = harness(); await h.worker(f.event());
  h.setPurchase(f.purchase({subscriptionState: "SUBSCRIPTION_STATE_EXPIRED", acknowledgementState: "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
    lineItems: [{productId: "play.creator.month", expiryTime: new Date(f.NOW - 1000).toISOString()}]}));
  await h.worker(f.event("expired")); assert.equal(h.db.data.get("users/A").quotaPlan, "free");
  assert.equal(h.db.data.get("users/A/entitlements/ai").plan, null); assert.equal(h.calls.ack, 1);
});
test("shared native/RTDN resolver never grants on an unknown state or acknowledges a hold/paused/pending", () => {
  const mapping = {"play.creator.month": "creator"};
  for (const state of ["SUBSCRIPTION_STATE_PENDING", "SUBSCRIPTION_STATE_ON_HOLD", "SUBSCRIPTION_STATE_PAUSED"]) {
    const value = resolveGooglePlaySubscriptionState({purchase: f.purchase({subscriptionState: state}), productIdToPlan: mapping});
    assert.equal(value.shouldGrantEntitlement, false); assert.equal(value.needsAcknowledgement, false);
  }
  assert.throws(() => resolveGooglePlaySubscriptionState({purchase: f.purchase({subscriptionState: "new"}), productIdToPlan: mapping}));
});
test("native restore and RTDN share atomic CAS: a late foreground response cannot overwrite a background completion", async () => {
  const h = harness(), native = createGooglePlayNativeStore({...h.deps, HttpsError});
  const purchase = f.purchase(); const state = resolveGooglePlaySubscriptionState({purchase, productIdToPlan: {"play.creator.month": "creator"}, nowEpochSeconds: f.NOW / 1000});
  const prepared = await native.prepare({uid: "A", packageName: f.PACKAGE, purchaseToken: f.TOKEN, purchase, state});
  await h.worker(f.event());
  assert.equal((await native.apply(prepared)).duplicated, true);
  assert.equal(h.db.data.get("users/A/entitlements/ai").status, "active");
  assert.equal(h.db.data.get("aiSubscriptionPurchaseGates/A").status, "confirmed");
});
test("new native verification uses the same atomic projection even when no RTDN event exists", async () => {
  const h = harness(), native = createGooglePlayNativeStore({...h.deps, HttpsError}), purchase = f.purchase({acknowledgementState: "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED"});
  const state = resolveGooglePlaySubscriptionState({purchase, productIdToPlan: {"play.creator.month": "creator"}, nowEpochSeconds: f.NOW / 1000});
  const prepared = await native.prepare({uid: "A", packageName: f.PACKAGE, purchaseToken: f.TOKEN, purchase, state});
  await native.apply(prepared);
  assert.equal(h.db.data.get("users/A").aiSubscriptionPlayTokenHash, f.tokenHash(f.PACKAGE, f.TOKEN));
  assert.equal(h.db.data.get("users/A/entitlements/ai").playPurchaseTokenHash, f.tokenHash(f.PACKAGE, f.TOKEN));
  assert.equal(h.calls.fetch, 0, "the persistence adapter does not initiate provider IO");
});
test("account index cannot redirect a Google-confirmed account hash to another UID", async () => {
  const h = harness({[`playSubscriptionAccounts/${f.accountHash("A")}`]: {uid: "B"}, "users/B": {role: "user"}});
  assert.equal((await h.worker(f.event())).status, "review_required"); assert.equal(h.calls.ack, 0);
  assert.equal(h.db.data.has("users/B/entitlements/ai"), false);
});
test("account deletion after ACK cannot recreate an account or publish an entitlement", async () => {
  const h = harness(), ack = h.deps.acknowledge;
  h.deps.acknowledge = async value => { await ack(value); h.db.data.set("accountCommerceLifecycle/A", {status: "deleting"}); h.db.data.delete("users/A"); };
  assert.equal((await h.worker(f.event())).status, "review_required"); assert.equal(h.calls.ack, 1);
  assert.equal(h.db.data.has("users/A"), false); assert.equal(h.db.data.has("users/A/entitlements/ai"), false);
});
test("superseded token cannot downgrade its replacement, even from a real delayed expiry event", async () => {
  const h = harness(); await h.worker(f.event());
  const tokenB = "local-token-B"; h.setPurchase(f.purchase({linkedPurchaseToken: f.TOKEN, acknowledgementState: "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED"}));
  const replacement = f.event("replacement", {subscriptionNotification: {version: "1.0", notificationType: 4, purchaseToken: tokenB}});
  assert.equal((await h.worker(replacement)).status, "active");
  h.setPurchase(f.purchase({subscriptionState: "SUBSCRIPTION_STATE_EXPIRED", acknowledgementState: "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
    lineItems: [{productId: "play.creator.month", expiryTime: new Date(f.NOW - 1000).toISOString()}]}));
  assert.equal((await h.worker(f.event("old-token-expired"))).status, "review_required");
  assert.equal(h.db.data.get("users/A/entitlements/ai").playPurchaseTokenHash, f.tokenHash(f.PACKAGE, tokenB));
  assert.equal(h.db.data.get("users/A").aiSubscriptionStatus, "active");
});
test("paused storefront does not block already-paid reconciliation or turn new sales on", async () => {
  const data = f.initial(); data["appConfig/paymentMethods"].aiSubscriptions.enabled = false;
  const h = harness(data); assert.equal((await h.worker(f.event())).status, "active");
  assert.equal(h.db.data.get("appConfig/paymentMethods").aiSubscriptions.enabled, false);
});
test("malformed allowance is not zero, and lost provider API permissions stop safely after one attempt", async () => {
  const day = new Date(f.NOW).toISOString().slice(0, 10);
  const broken = harness({[`googlePlayRtdnBudgets/${day}`]: {reservedApiCalls: "0"}});
  await broken.worker(f.event()); assert.equal(broken.calls.fetch, 0);
  const denied = harness(); denied.deps.fetchPurchase = async () => { denied.calls.fetch++; throw Object.assign(new Error("sensitive"), {status: 403}); };
  assert.equal((await denied.worker(f.event())).status, "review_required"); await denied.worker(f.event()); assert.equal(denied.calls.fetch, 1);
});
test("malformed token lease cannot silently become an available lock", async () => {
  const parsed = readRtdn(f.event(), f.config);
  const h = harness({[`googlePlayRtdnTokens/${parsed.tokenID}`]: {fence: "unknown", leaseUntilMs: "0"}});
  await h.worker(f.event()); assert.equal(h.calls.fetch, 0); assert.equal(h.calls.ack, 0);
});
test("Play account binding is durable before store launch and removed only by the matching reviewed deletion", async () => {
  const {createSubscriptionPurchaseHandlers} = require("../src/payments/subscription-purchase-exports");
  const h = harness(); h.db.data.delete("aiSubscriptionPurchaseGates/A"); h.db.data.delete(`playSubscriptionAccounts/${f.accountHash("A")}`);
  const gate = createSubscriptionPurchaseHandlers(h.deps).gate;
  const purchase = {uid: "A", requestID: "11111111-1111-4111-8111-111111111111", provider: "play_store", plan: "creator", period: "monthly", productID: "play.creator.month"};
  await gate.reserve(purchase); assert.equal(h.db.data.get(`playSubscriptionAccounts/${f.accountHash("A")}`).uid, "A");
  await gate.cancel(purchase); h.db.data.set("accountCommerceLifecycle/A", {status: "deleting", operationId: "delete-A"});
  await assert.rejects(gate.cleanupDeletedAccount({uid: "A", operationID: "foreign"}));
  await gate.cleanupDeletedAccount({uid: "A", operationID: "delete-A"});
  assert.equal(h.db.data.has(`playSubscriptionAccounts/${f.accountHash("A")}`), false);
});
test("real Google HTTP adapter rejects foreign package before credentials/network and sanitizes provider errors", async () => {
  const fs = require("node:fs"), vm = require("node:vm"); let authCalls = 0, fetches = 0;
  class FakeAuth { async getClient() { authCalls++; return {getAccessToken: async () => "fake"}; } }
  const context = {module: {exports: {}}, require: name => name === "google-auth-library" ? {GoogleAuth: FakeAuth} : require("../src/payments/google-play-contract"), AbortSignal,
    fetch: async (_url, options) => { fetches++; assert.ok(options.signal); return {ok: false, status: 403, json: async () => ({error: {message: f.TOKEN}})}; }};
  vm.runInNewContext(fs.readFileSync(require.resolve("../src/payments/google-play-subscriptions"), "utf8"), context);
  await assert.rejects(context.module.exports.fetchGooglePlaySubscriptionPurchase({packageName: "foreign", purchaseToken: f.TOKEN}), {code: "invalid-argument"});
  assert.equal(authCalls, 0); assert.equal(fetches, 0);
  await assert.rejects(context.module.exports.fetchGooglePlaySubscriptionPurchase({packageName: f.PACKAGE, purchaseToken: f.TOKEN}), error => error.status === 403 && !error.message.includes(f.TOKEN) && !error.payload);
});
