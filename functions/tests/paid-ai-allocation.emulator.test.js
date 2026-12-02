"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const fs = require("node:fs"), path = require("node:path");
const {initializeApp, deleteApp} = require("firebase-admin/app");
const {getFirestore, FieldValue} = require("firebase-admin/firestore");
const {initializeTestEnvironment, assertFails} = require("@firebase/rules-unit-testing");
const {doc, getDoc, setDoc, deleteDoc} = require("firebase/firestore");
const {preparePaidAiReservation} = require("../src/security/paid-ai-reservation");
const {createGooglePlayRtdnWorker} = require("../src/payments/google-play-rtdn-worker");
const {readAccountWriteLifecycle, recordAccountWriteLifecycle} = require("../src/security/account-commerce-lifecycle");
const {fixture, googleOrder, NOW} = require("./helpers/paid-ai-allocation-fixtures");
const play = require("./helpers/google-play-rtdn-fixtures");
let app, db, env, f;
async function reserve(id, {uid = "buyer", now = NOW, request = {}, invalidWrite = false} = {}) {
  return db.runTransaction(async transaction => {
    const r = await preparePaidAiReservation({transaction, firestore: db, uid, enabled: true, now, request: {...f.request, requestId: id, ...request}});
    if (!r.allowed) throw Error(r.reason);
    r.commit();
    transaction.set(db.doc(`users/${uid}/aiUsage/day`), invalidWrite ? {bad: undefined} : {lastRequest: id});
    return r;
  });
}
test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(127\.0\.0\.1|localhost):8187$/);
  env = await initializeTestEnvironment({projectId: "demo-skydown-catalog", firestore: {host: "127.0.0.1", port: 8187,
    rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
  app = initializeApp({projectId: "demo-skydown-catalog"}, "paid-ai-allocation-local"); db = getFirestore(app);
});
test.beforeEach(async () => {
  await env.clearFirestore(); f = fixture({yearly: true});
  const b = db.batch(); b.set(db.doc("users/buyer"), {role: "user"});
  b.set(db.doc("accountCommerceLifecycle/buyer"), {status: "active"});
  b.set(db.doc("users/buyer/entitlements/ai"), f.entitlement); b.set(db.doc("adminConfig/aiPaidPolicy"), f.policy); await b.commit();
});
test.after(async () => { if (db) await db.terminate(); if (app) await deleteApp(app); if (env) await env.cleanup(); });
test("parallel annual requests serialize first anchor/terms and cannot exceed the current monthly allowance", async () => {
  const results = await Promise.allSettled([reserve("a", {request: {estimatedUnitMicros: 500000}}),
    reserve("b", {request: {estimatedUnitMicros: 500000}}), reserve("c", {request: {estimatedUnitMicros: 500000}})]);
  assert.equal(results.filter(r => r.status === "fulfilled").length, 2);
  const month = await db.collection("users/buyer/aiPaidBudgets").get(), term = await db.collection("users/buyer/aiPaidTermBudgets").get();
  assert.equal(month.size, 1); assert.equal(term.size, 1);
  assert.equal(month.docs[0].data().reservedEurMicros, 1000000); assert.equal(term.docs[0].data().reservedEurMicros, 1000000);
  assert.equal((await db.collection("users/buyer/aiPaidTerms").get()).size, 1);
});
test("parallel identical request IDs authorize one run only, including after process recreation", async () => {
  let runs = 0;
  const run = async () => { await reserve("same"); runs++; };
  const outcomes = await Promise.allSettled([run(), run()]);
  assert.equal(outcomes.filter(r => r.status === "fulfilled").length, 1); assert.equal(runs, 1);
  await assert.rejects(reserve("same"), /paid_request_already_reserved/);
});
test("failure after budget preparation rolls anchor/terms/both ledgers/request/daily counter back together", async () => {
  await assert.rejects(reserve("broken", {invalidWrite: true}));
  for (const collection of ["aiPaidContracts", "aiPaidTerms", "aiPaidBudgets", "aiPaidTermBudgets", "aiPaidRequests", "aiUsage"])
    assert.equal((await db.collection(`users/buyer/${collection}`).get()).size, 0);
});
test("renewed month within annual term has new monthly allowance but retains term total and request identity", async () => {
  const first = await reserve("first", {request: {estimatedUnitMicros: 1000000}});
  const next = first.window.endMillis;
  await assert.rejects(reserve("first", {now: next}), /paid_request_already_reserved/);
  const second = await reserve("second", {now: next});
  assert.notEqual(first.window.id, second.window.id); assert.equal(second.ledger.reservedEurMicros, 10000);
  assert.equal(second.termLedger.reservedEurMicros, 1010000);
});
test("provider/plan/term switch retains monthly spend, limits and the original account anchor", async () => {
  const first = await reserve("first", {request: {estimatedUnitMicros: 1000000}});
  const next = fixture({provider: "play_store", yearly: true, plan: "studio", reference: "new-order"});
  await db.doc("users/buyer/entitlements/ai").set(next.entitlement); await db.doc("adminConfig/aiPaidPolicy").set(next.policy);
  await assert.rejects(reserve("second", {request: {...next.request, expectedPlan: "studio"}}), /paid_period_budget_reached/);
  assert.equal((await db.doc("users/buyer/aiPaidContracts/anchor").get()).data().anchorEpochSeconds, f.period.startEpochSeconds);
  assert.equal((await db.doc(`users/buyer/aiPaidBudgets/${first.window.id}`).get()).data().reservedEurMicros, 1000000);
});
test("pinned terms cannot be changed midterm by increasing amounts or revision", async () => {
  await reserve("first"); await db.doc("adminConfig/aiPaidPolicy").update({revision: "other_revision"});
  await assert.rejects(reserve("second"), /paid_terms_migration_required/);
  assert.equal((await db.collection("users/buyer/aiPaidRequests").get()).size, 1);
});
test("missing account, deletion, refund, policy pause and funded expiry block without provider side effects", async () => {
  await db.doc("accountCommerceLifecycle/buyer").set({status: "deleting"});
  await assert.rejects(reserve("deleting"), /paid_account_unavailable/);
  await db.doc("accountCommerceLifecycle/buyer").set({status: "active"});
  await db.doc("users/buyer/entitlements/ai").update({status: "canceled"});
  await assert.rejects(reserve("refunded"), /paid_period_unverified/);
  await db.doc("users/buyer/entitlements/ai").set(f.entitlement);
  await assert.rejects(reserve("expired", {now: f.period.endEpochSeconds * 1000}), /paid_period_unverified/);
  await db.doc("adminConfig/aiPaidPolicy").update({enabled: false});
  await assert.rejects(reserve("paused"), /paid_policy_not_enabled/);
  await db.doc("users/buyer").delete(); await assert.rejects(reserve("deleted"), /paid_account_unavailable/);
});
test("old schema-1 spending requires explicit migration, not an empty new ledger", async () => {
  await db.doc("users/buyer/aiPaidBudgets/legacy").set({schemaVersion: 1, reservedEurMicros: 1});
  await assert.rejects(reserve("new"), /paid_terms_migration_required/);
  assert.equal((await db.collection("users/buyer/aiPaidContracts").get()).size, 0);
});
test("new private terms, anchor, term budgets and reservation records deny all client access including owner", async () => {
  const r = await reserve("private");
  for (const [uid, claims] of [["buyer", {}], ["other", {}], ["owner", {role: "owner"}]]) {
    const client = env.authenticatedContext(uid, claims).firestore();
    for (const p of ["aiPaidContracts/anchor", `aiPaidTerms/${r.reservation.termId}`, `aiPaidTermBudgets/${r.reservation.termId}`,
      `aiPaidBudgets/${r.window.id}`, `aiPaidRequests/${r.requestKey}`]) {
      await assertFails(getDoc(doc(client, `users/buyer/${p}`))); await assertFails(setDoc(doc(client, `users/buyer/${p}`), {schemaVersion: 2}));
      await assertFails(deleteDoc(doc(client, `users/buyer/${p}`)));
    }
  }
});
test("closed-app Google completion projects verified funded order and authorizes monthly AI in one shared contract", async () => {
  f = fixture({provider: "play_store", yearly: true, start: play.NOW - 1000, end: Date.UTC(2027, 10, 6, 12)});
  for (const [p, data] of Object.entries(play.initial())) await db.doc(p).set(data);
  await db.doc("appConfig/paymentMethods").update({"aiSubscriptions.androidCreatorYearlyProductId": f.entitlement.productId});
  await db.doc("adminConfig/aiPaidPolicy").set(f.policy);
  const h = play.deps(db); let orderCalls = 0;
  h.setPurchase(play.purchase({lineItems: [{productId: f.entitlement.productId, latestSuccessfulOrderId: f.entitlement.purchaseReference,
    expiryTime: new Date(f.period.endEpochSeconds * 1000).toISOString()}]}));
  Object.assign(h.deps, {readLifecycle: readAccountWriteLifecycle, recordLifecycle: recordAccountWriteLifecycle,
    paidPolicyEnabled: true,
    timestamp: () => FieldValue.serverTimestamp(), deleteField: () => FieldValue.delete(),
    fetchOrder: async () => { orderCalls++; return googleOrder(f, play.TOKEN); }});
  await db.doc("aiSubscriptionPurchaseGates/A").update({productID: f.entitlement.productId, period: "yearly"});
  assert.equal((await createGooglePlayRtdnWorker(h.deps, play.config)(play.event())).status, "active");
  const projected = (await db.doc("users/A/entitlements/ai").get()).data();
  assert.deepEqual(projected.paidAiPeriod, f.period); assert.equal(orderCalls, 1); assert.equal(h.calls.fetch + h.calls.ack + orderCalls, 4);
  const r = await reserve("closed-app", {uid: "A", now: play.NOW}); assert.equal(r.allowed, true);
  assert.equal(r.remainingEurMicros, 990000);
  assert.equal(JSON.stringify(projected).includes(play.TOKEN), false);
});
test("missing Google cost proof cannot strand ACK; later proof repair retains individual limits and closes AI until verified", async () => {
  f = fixture({provider: "play_store", start: play.NOW - 1000, end: play.NOW + 30 * 86400000});
  for (const [p, data] of Object.entries(play.initial())) await db.doc(p).set(data);
  await db.doc("appConfig/paymentMethods").update({"aiSubscriptions.androidCreatorProductId": f.entitlement.productId});
  await db.doc("adminConfig/aiPaidPolicy").set(f.policy);
  await db.doc("aiSubscriptionPurchaseGates/A").update({productID: f.entitlement.productId});
  const h = play.deps(db);
  h.setPurchase(play.purchase({lineItems: [{productId: f.entitlement.productId, latestSuccessfulOrderId: f.entitlement.purchaseReference,
    expiryTime: new Date(f.period.endEpochSeconds * 1000).toISOString()}]}));
  Object.assign(h.deps, {readLifecycle: readAccountWriteLifecycle, recordLifecycle: recordAccountWriteLifecycle,
    paidPolicyEnabled: true, timestamp: () => FieldValue.serverTimestamp(), deleteField: () => FieldValue.delete(),
    fetchOrder: async () => { throw Error(`timeout with private ${play.TOKEN}`); }});
  const worker = createGooglePlayRtdnWorker(h.deps, play.config);
  assert.equal((await worker(play.event())).status, "active"); assert.equal(h.calls.ack, 1);
  await assert.rejects(reserve("no-funded-proof", {uid: "A", now: play.NOW}), /paid_period_unverified/);
  const review = await db.collection("aiSubscriptionReview").get();
  assert.equal(review.size, 1); assert.equal(review.docs[0].data().reason, "paid_order_lookup_unavailable");
  assert.equal(JSON.stringify(review.docs.map(d => d.data())).includes(play.TOKEN), false);
  await db.doc("users/A").update({aiTextRequestsPerDay: 17});
  h.deps.fetchOrder = async () => googleOrder(f, play.TOKEN);
  assert.equal((await worker(play.event("restore-proof"))).status, "active");
  assert.equal((await db.doc("users/A").get()).data().aiTextRequestsPerDay, 17);
  assert.equal(h.calls.ack, 1); assert.equal((await reserve("funded-proof", {uid: "A", now: play.NOW})).allowed, true);
});
