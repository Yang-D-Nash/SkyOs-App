"use strict";
// Simulated API bodies/JWS verification only; no Apple credentials, SDK requests or Firestore SDK.
const test = require("node:test"), assert = require("node:assert/strict");
const {fixture, transaction, renewal, response, request, NOW, GROUP} = require("./helpers/apple-current-fixtures");
const native = require("./helpers/apple-native-fixtures"), {memoryFirestore} = require("./helpers/chat-memory-firestore");
const {createAppleCurrentStatusSync} = require("../src/payments/apple-current-status-sync");
const {createDeterministicAppAccountToken} = require("../src/payments/app-store-subscriptions");
async function state(options, req = request()) {return fixture(options).sync.resolve(req);}
function past() {return transaction({purchaseDate: NOW-172800000, expiresDate: NOW-86400000});}
for (const [code, expected, t, r] of [[1, "active", transaction(), renewal()], [2, "expired", past(), renewal()],
  [3, "past_due", past(), renewal({isInBillingRetryPeriod: true})],
  [4, "active", past(), renewal({isInBillingRetryPeriod: true, gracePeriodExpiresDate: NOW+86400000})],
  [5, "canceled", transaction({revocationDate: NOW-100}), renewal()]])
  test(`current Apple status ${code} maps to ${expected} from verified server data`, async () => {
    const value = await state({body: response(code), t, r});
    assert.equal(value.status, expected); assert.equal(value.currentStatusProof.statusCode, code);
    assert.equal(value.currentStatusProof.reportedStatusCode, code);
    assert.equal(value.paidAiPeriod !== null, code === 1);
    const f = native.fixture(memoryFirestore(native.initial())); await f.store.apply({uid: "A", state: value});
    assert.equal(f.db.data.get("users/A").aiSubscriptionStatus, expected);
    assert.equal(f.db.data.get("users/A/entitlements/ai").status, expected);
  });
test("auto-renew off keeps current service until expiration and never resets individualized limits", async () => {
  const f = native.fixture(memoryFirestore(native.initial())); await f.store.apply({uid: "A", state: await state()});
  f.db.data.get("users/A").aiTextRequestsPerDay = 7;
  const value = await state({r: renewal({autoRenewStatus: 0, signedDate: NOW-100})});
  await f.store.apply({uid: "A", state: value});
  assert.equal(f.db.data.get("users/A").aiSubscriptionStatus, "active");
  assert.equal(f.db.data.get("users/A").aiSubscriptionCancelAtPeriodEnd, true);
  assert.equal(f.db.data.get("users/A").aiTextRequestsPerDay, 7);
});
test("signed expiration is enforced by time even if envelope still says active", async () => {
  const value = await state({t: past()}); assert.equal(value.status, "expired");
  assert.equal(value.currentStatusProof.reportedStatusCode, 1); assert.equal(value.currentStatusProof.statusCode, 2);
});
test("signed revocation overrides active API envelope; an old active receipt cannot resurrect access", async () => {
  const f = native.fixture(memoryFirestore(native.initial())); await f.store.apply({uid: "A", state: await state()});
  const revoked = await state({t: transaction({revocationDate: NOW-100, signedDate: NOW-50}), r: renewal({signedDate: NOW-40})});
  await f.store.apply({uid: "A", state: revoked});
  await assert.rejects(f.store.apply({uid: "A", state: await state()}), {code: "failed-precondition"});
  assert.equal(f.db.data.get("users/A/entitlements/ai").status, "canceled");
});
test("grace grants only evidenced access, not a longer paid AI period; expiry can shorten access to paid end", async () => {
  const f = native.fixture(memoryFirestore(native.initial())), r = renewal({isInBillingRetryPeriod: true, gracePeriodExpiresDate: NOW+86400000});
  const grace = await state({body: response(4), t: past(), r}); await f.store.apply({uid: "A", state: grace});
  assert.equal(grace.paidAiPeriod, null); assert.equal(grace.currentPeriodEndEpochSeconds, (NOW+86400000)/1000);
  const later = NOW+86400001, ended = await state({body: response(4), t: past(), r, now: () => later});
  const next = native.fixture(f.db, {now: () => later}); await next.store.apply({uid: "A", state: ended});
  assert.equal(f.db.data.get("users/A").aiSubscriptionStatus, "past_due");
  assert.equal(f.db.data.get("users/A").quotaPlan, "free");
});
test("renewal uses current transaction, not old client payload, and retains custom limits", async () => {
  const f = native.fixture(memoryFirestore(native.initial())); await f.store.apply({uid: "A", state: await state()});
  f.db.data.get("users/A").aiTextRequestsPerDay = 7;
  const t = transaction({transactionId: "local-transaction-2", expiresDate: NOW+172800000, signedDate: NOW-100});
  const newer = await state({t, r: renewal({signedDate: NOW-90})}); await f.store.apply({uid: "A", state: newer});
  assert.equal(f.db.data.get("users/A").aiSubscriptionTransactionId, "local-transaction-2");
  assert.equal(f.db.data.get("users/A").aiTextRequestsPerDay, 7);
});
test("empty client history restores current state only from the owned canonical anchor", async () => {
  const f = fixture(); const value = await f.sync.resolve(request({decodedTransactions: [], previous: {
    provider: "app_store", environment: "Production", originalTransactionId: "local-original-1"}}));
  assert.equal(value.status, "active"); assert.equal(f.calls.read[0].originalTransactionId, "local-original-1");
  const empty = fixture(); assert.deepEqual(await empty.sync.resolve(request({decodedTransactions: []})), {status: "inactive"});
  assert.equal(empty.calls.read.length, 0);
});
test("missing authenticated status source fails closed, never falls back to the signed client receipt", async () => {
  const sync = createAppleCurrentStatusSync({appAccountToken: createDeterministicAppAccountToken});
  await assert.rejects(sync.resolve(request()), {code: "unavailable", reason: "apple_current_service_unavailable"});
});
const invalid = [
  ["wrong response bundle", o => {o.body.bundleId = "foreign.bundle";}],
  ["wrong response app ID", o => {o.body.appAppleId = 456;}],
  ["wrong response environment", o => {o.body.environment = "Sandbox";}],
  ["empty status list", o => {o.body.data = [];}],
  ["unknown status", o => {o.body.data[0].lastTransactions[0].status = 42;}],
  ["string status", o => {o.body.data[0].lastTransactions[0].status = "1";}],
  ["oversized receipt", o => {o.body.data[0].lastTransactions[0].signedTransactionInfo = "a".repeat(16385);} ],
  ["missing renewal signature", o => {delete o.body.data[0].lastTransactions[0].signedRenewalInfo;}],
  ["foreign appAccountToken", o => {o.t.appAccountToken = createDeterministicAppAccountToken("B");}],
  ["missing account binding", o => {delete o.t.appAccountToken;}],
  ["foreign renewal token", o => {o.r.appAccountToken = createDeterministicAppAccountToken("B");}],
  ["foreign transaction bundle", o => {o.t.bundleId = "foreign.bundle";}],
  ["foreign transaction environment", o => {o.t.environment = "Sandbox";}],
  ["foreign renewal environment", o => {o.r.environment = "Sandbox";}],
  ["wrong lineage", o => {o.r.originalTransactionId = "other-original";}],
  ["wrong renewal product", o => {o.r.productId = "ios.studio.month";}],
  ["wrong group", o => {o.t.subscriptionGroupIdentifier = "other-group";}],
  ["unsupported product type", o => {o.t.type = "Consumable";}],
  ["unmapped SKU", o => {o.t.productId = "unknown"; o.r.productId = "unknown";}],
  ["future purchase", o => {o.t.purchaseDate = NOW+1;}],
  ["invalid date type", o => {o.t.expiresDate = String(o.t.expiresDate);} ],
  ["future transaction signature", o => {o.t.signedDate = NOW+300001;}],
  ["future renewal signature", o => {o.r.signedDate = NOW+300001;}],
  ["multiple seats", o => {o.t.quantity = 2;}],
  ["unknown auto-renew value", o => {o.r.autoRenewStatus = 2;}],
  ["revocation without signed evidence", o => {o.body.data[0].lastTransactions[0].status = 5;}],
  ["expiration contradicts future paid term", o => {o.body.data[0].lastTransactions[0].status = 2;}],
  ["grace without signed end", o => {o.body.data[0].lastTransactions[0].status = 4;}],
  ["invalid revocation", o => {o.t.revocationDate = 0;}],
];
for (const [label, mutate] of invalid) test(`rejects ${label} without changing stored entitlements`, async () => {
  const f = native.fixture(memoryFirestore(native.initial())); await f.store.apply({uid: "A", state: await state()});
  const before = structuredClone([...f.db.data]), options = {body: response(), t: transaction(), r: renewal()}; mutate(options);
  await assert.rejects(async () => f.store.apply({uid: "A", state: await state(options)}));
  assert.deepEqual([...f.db.data], before);
});
test("bounds entire response before cryptographic work", async () => {
  const body = response(); body.data[0].lastTransactions = Array(17).fill(body.data[0].lastTransactions[0]);
  const f = fixture({body}); await assert.rejects(f.sync.resolve(request())); assert.equal(f.calls.verify.length, 0);
  const batch = response(); batch.data[0].lastTransactions = Array.from({length: 16}, (_, i) => ({status: 1,
    originalTransactionId: String(i), signedTransactionInfo: "a".repeat(16384), signedRenewalInfo: "b".repeat(16384)}));
  const g = fixture({body: batch}); await assert.rejects(g.sync.resolve(request()), {reason: "apple_status_jws_limit"});
  assert.equal(g.calls.verify.length, 0);
});
test("Sandbox needs explicit server policy and never creates paid AI financing", async () => {
  const body = response(); body.environment = "Sandbox";
  const options = {body, t: transaction({environment: "Sandbox"}), r: renewal({environment: "Sandbox"})};
  const req = request({decodedTransactions: [{environment: "Sandbox", payload: transaction()}]});
  await assert.rejects(fixture(options).sync.resolve(req), {reason: "apple_status_environment_not_approved"});
  await assert.rejects(fixture({...options, allowSandbox: "false"}).sync.resolve(req), {reason: "apple_status_environment_not_approved"});
  const accepted = await fixture({...options, allowSandbox: true}).sync.resolve(req); assert.equal(accepted.paidAiPeriod, null);
  assert.equal(accepted.environment, "Sandbox");
});
test("mixed environments are not resolved by fallback; next renewal product does not change current plan", async () => {
  const req = request(); req.decodedTransactions.push({environment: "Sandbox", payload: transaction()});
  const f = fixture(); await assert.rejects(f.sync.resolve(req), {reason: "apple_status_anchor_invalid"}); assert.equal(f.calls.read.length, 0);
  assert.equal((await state({r: renewal({autoRenewProductId: "ios.studio.month"})})).plan, "creator");
});
test("timeout, rejected credentials/response and signature failures do not revoke or grant anything", async () => {
  const f = native.fixture(memoryFirestore(native.initial())), before = structuredClone([...f.db.data]);
  for (const options of [{readStatus: async () => {throw Object.assign(new Error("private-detail"), {reason: "apple_status_http_401"});}},
    {readStatus: () => new Promise(() => {}), timeoutMillis: 5}, {verifyPayload: async () => {throw Error("fake invalid signature");}}]) {
    await assert.rejects(async () => f.store.apply({uid: "A", state: await state(options)}));
    assert.deepEqual([...f.db.data], before);
  }
});
test("a receipt-only state and a tampered current proof can never activate the store", async () => {
  const f = native.fixture(memoryFirestore(native.initial())), value = await state();
  const old = {...value}; delete old.currentStatusProof;
  await assert.rejects(f.store.apply({uid: "A", state: old}), {code: "failed-precondition"});
  value.currentPeriodEndEpochSeconds += 1000; await assert.rejects(f.store.apply({uid: "A", state: value}), {code: "failed-precondition"});
  assert.equal(f.db.data.has("users/A/entitlements/ai"), false);
});
test("duplicate current reads advance the watermark but not quota or event count; late response is rejected", async () => {
  const f = native.fixture(memoryFirestore(native.initial()), {now: () => NOW+100});
  await f.store.apply({uid: "A", state: await state()}); f.db.data.get("users/A").aiTextRequestsPerDay = 7;
  await f.store.apply({uid: "A", state: await state({now: () => NOW+50})});
  assert.equal(f.db.data.get("users/A/entitlements/ai").appleStatusRequestStartedAtEpochMillis, NOW+50);
  const before = structuredClone([...f.db.data]);
  await assert.rejects(f.store.apply({uid: "A", state: await state({now: () => NOW+20})}), {code: "failed-precondition"});
  assert.deepEqual([...f.db.data], before); assert.equal(f.db.data.get("users/A").aiTextRequestsPerDay, 7);
  assert.equal([...f.db.data.keys()].filter(p => p.startsWith("users/A/entitlementEvents/")).length, 1);
});
test("newer signed revocation of same transaction is not hidden by an older request start", async () => {
  const f = native.fixture(memoryFirestore(native.initial()), {now: () => NOW+100});
  await f.store.apply({uid: "A", state: await state({now: () => NOW+50})});
  const revoked = await state({t: transaction({revocationDate: NOW-100, signedDate: NOW-50}),
    r: renewal({signedDate: NOW-40}), now: () => NOW+20});
  await f.store.apply({uid: "A", state: revoked});
  assert.equal(f.db.data.get("users/A/entitlements/ai").status, "canceled");
  assert.equal(f.db.data.get("users/A/entitlements/ai").appleStatusRequestStartedAtEpochMillis, NOW+50);
});
test("stale proof and concurrent account deletion/role change are rejected before writes", async () => {
  const value = await state();
  const stale = native.fixture(memoryFirestore(native.initial()), {now: () => NOW+60001});
  await assert.rejects(stale.store.apply({uid: "A", state: value}));
  for (const extra of [{"users/A": {role: "owner"}}, {"accountCommerceLifecycle/A": {status: "deleting"}}]) {
    const f = native.fixture(memoryFirestore({...native.initial(), ...extra})), before = structuredClone([...f.db.data]);
    await assert.rejects(f.store.apply({uid: "A", state: value})); assert.deepEqual([...f.db.data], before);
  }
});
function twoRows({secondGroup = false, unknownProduct = false, equalPurchase = false, duplicateLineage = false} = {}) {
  const body = response(), other = {status: 5, originalTransactionId: duplicateLineage ? "local-original-1" : "local-original-2",
    signedTransactionInfo: "second-transaction", signedRenewalInfo: "second-renewal"};
  if (secondGroup) body.data.push({subscriptionGroupIdentifier: "other-group", lastTransactions: [other]});
  else body.data[0].lastTransactions.push(other);
  const newer = transaction({originalTransactionId: other.originalTransactionId, transactionId: "newer-transaction",
    purchaseDate: equalPurchase ? NOW-1000 : NOW-500, signedDate: NOW-100, revocationDate: NOW-50,
    subscriptionGroupIdentifier: secondGroup ? "other-group" : GROUP, productId: unknownProduct ? "unknown-product" : "ios.creator.month"});
  const otherRenewal = renewal({originalTransactionId: other.originalTransactionId, productId: newer.productId, signedDate: NOW-90});
  return {body, verifyPayload: async args => {
    if (args.signedPayload.startsWith("second-")) return args.kind === "transaction" ? newer : otherRenewal;
    return args.kind === "transaction" ? transaction() : renewal();
  }};
}
test("newer revoked purchase wins over an older long-running active transaction", async () => {
  const value = await state(twoRows()); assert.equal(value.status, "canceled"); assert.equal(value.transactionId, "newer-transaction");
});
for (const [name, options] of [["multiple configured groups", {secondGroup: true}], ["unknown product in relevant group", {unknownProduct: true}],
  ["tied current transactions", {equalPurchase: true}], ["duplicate lineage entries", {duplicateLineage: true}]])
  test(`${name} never silently falls back to the old active transaction`, async () => {
    await assert.rejects(state(twoRows(options)));
  });
test("late success after a local timeout cannot write a grant", async () => {
  let complete; const pending = new Promise(resolve => {complete = resolve;}), f = native.fixture(memoryFirestore(native.initial()));
  const before = structuredClone([...f.db.data]);
  await assert.rejects(async () => f.store.apply({uid: "A", state: await state({readStatus: () => pending, timeoutMillis: 5})}));
  complete(response()); await new Promise(resolve => setImmediate(resolve)); assert.deepEqual([...f.db.data], before);
});
test("account B cannot use A's current server transaction", async () => {
  await assert.rejects(fixture().sync.resolve(request({uid: "B"})), {reason: "apple_current_receipt_binding_mismatch"});
  const data = native.initial(); data["users/B"] = {role: "user", quotaPlan: "free"};
  data["aiSubscriptionPurchaseGates/B"] = structuredClone(data["aiSubscriptionPurchaseGates/A"]);
  const f = native.fixture(memoryFirestore(data)), before = structuredClone([...f.db.data]);
  await assert.rejects(f.store.apply({uid: "B", state: await state()}), {code: "failed-precondition"});
  assert.deepEqual([...f.db.data], before);
});
