"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const fs = require("node:fs"), path = require("node:path");
const {initializeApp, deleteApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
const {initializeTestEnvironment, assertFails} = require("@firebase/rules-unit-testing");
const {doc, getDoc, setDoc, deleteDoc} = require("firebase/firestore");
const {prepareAiFundingAdmission} = require("../src/security/ai-funding-admission");
const {createVerifiedFundingRecorder} = require("../src/security/paid-ai-funding-recorder");
const {allocationContext} = require("../src/security/paid-ai-allocation");
const {receiptKey} = require("../src/security/paid-ai-funding-policy");
const {hash} = require("../src/security/paid-ai-period");
const {MONTHLY_EUR_MICROS, RESERVATION_EUR_MICROS, REVISION} = require("../src/security/vertex-text-route");
const {readAccountWriteLifecycle, recordAccountWriteLifecycle} = require("../src/security/account-commerce-lifecycle");
const {fundingFixture, initial, NOW} = require("./helpers/ai-funding-fixtures");
let db, app, env, f, record;
function reserve(id, options = {}) {
  return db.runTransaction(async transaction => {
    const uid = options.uid || "A", expectedRole = uid === "team" ? "admin" : "user";
    const r = await prepareAiFundingAdmission({transaction, firestore: db, uid, expectedRole,
      expectedPlan: uid === "A" ? f.entitlement.plan : null, request: {...f.request, requestId: id},
      boundedTextRoute: true, fundingEnabled: true, paidPolicyEnabled: true, now: NOW,
      resolveRole: role => role, readAccountWriteLifecycle, recordAccountWriteLifecycle, ...options});
    if (!r.allowed) throw Error(r.reason);
    r.commit();
    transaction.set(db.doc(`users/${uid}/aiUsage/day`), options.invalidWrite ? {bad: undefined} : {lastRequest: id});
    return r;
  });
}
const funded = () => record({uid: "A", proof: f.proof});
const fundingRef = () => db.doc(`users/A/aiPaidFunding/${allocationContext(f).termID}`);
const operatorRef = () => db.doc("aiTextRouteBudgets/2026-02");
const operator = amount => ({month: "2026-02", currency: "EUR", revision: REVISION, reservedEurMicros: amount});
test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(127\.0\.0\.1|localhost):8187$/);
  env = await initializeTestEnvironment({projectId: "demo-skydown-catalog", firestore: {host: "127.0.0.1", port: 8187,
    rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
  app = initializeApp({projectId: "demo-skydown-catalog"}, "ai-funding-admission-local"); db = getFirestore(app);
  record = createVerifiedFundingRecorder({db, now: () => NOW, readLifecycle: readAccountWriteLifecycle, recordLifecycle: recordAccountWriteLifecycle});
});
test.beforeEach(async () => {
  await env.clearFirestore(); f = fundingFixture();
  const batch = db.batch(); for (const [p, data] of Object.entries(initial(f))) batch.set(db.doc(p), data); await batch.commit();
});
test.after(async () => { if (db) await db.terminate(); if (app) await deleteApp(app); if (env) await env.cleanup(); });
test("parallel duplicate net imports credit exactly once", async () => {
  const rows = await Promise.all([funded(), funded(), funded()]);
  assert.equal(rows.filter(r => r.credited).length, 1);
  assert.equal((await fundingRef().get()).data().creditedEurMicros, 1000000);
  assert.equal((await db.collection("aiFundingReceiptClaims").get()).size, 1);
});
test("parallel paid requests cannot overdraw confirmed net funding or create partially committed allowances", async () => {
  await funded(); await fundingRef().update({reservedEurMicros: 1000000 - 2 * RESERVATION_EUR_MICROS});
  const rows = await Promise.allSettled([reserve("a"), reserve("b"), reserve("c")]);
  assert.equal(rows.filter(r => r.status === "fulfilled").length, 2);
  assert.equal((await fundingRef().get()).data().reservedEurMicros, 1000000);
  assert.equal((await db.collection("users/A/aiPaidRequests").get()).size, 2);
  const month = (await db.collection("users/A/aiPaidBudgets").get()).docs[0].data();
  assert.equal(month.reservedEurMicros, 60000); assert.equal(month.counts.text, 2);
  assert.equal((await db.collection("aiRequestAdmissions").get()).size, 2);
  assert.equal((await operatorRef().get()).exists, false);
});
test("parallel identical admitted requests can authorize only one fake provider run", async () => {
  await funded(); let calls = 0;
  const run = async () => { await reserve("same"); calls++; };
  const rows = await Promise.allSettled([run(), run()]);
  assert.equal(rows.filter(r => r.status === "fulfilled").length, 1); assert.equal(calls, 1);
  assert.equal((await fundingRef().get()).data().reservedEurMicros, RESERVATION_EUR_MICROS);
});
test("full operator pool does not stop or subsidize funded customer requests", async () => {
  await funded(); await operatorRef().set(operator(MONTHLY_EUR_MICROS));
  assert.equal((await reserve("paid")).pool, "paid");
  assert.equal((await operatorRef().get()).data().reservedEurMicros, MONTHLY_EUR_MICROS);
  await assert.rejects(reserve("team", {uid: "team"}), /text_monthly_budget_reached/);
  assert.equal((await db.doc("users/team/aiUsage/day").get()).exists, false);
});
test("paid Studio can use 75 priced units without expanding the operator 2 EUR limit", async () => {
  f = fundingFixture({plan: "studio"});
  f.policy.plans.studio.budgetEurMicros = 2500000; f.policy.plans.studio.products[0].termBudgetEurMicros = 2500000;
  await db.doc("users/A/entitlements/ai").set(f.entitlement); await db.doc("adminConfig/aiPaidPolicy").set(f.policy);
  await funded(); await operatorRef().set(operator(MONTHLY_EUR_MICROS));
  for (let i = 0; i < 75; i++) await reserve(`studio-${i}`);
  assert.equal((await fundingRef().get()).data().reservedEurMicros, 2250000);
  assert.equal((await operatorRef().get()).data().reservedEurMicros, MONTHLY_EUR_MICROS);
});
test("team and free share one final operator slot; neither touches paid receipts", async () => {
  await funded(); await operatorRef().set(operator(MONTHLY_EUR_MICROS - RESERVATION_EUR_MICROS));
  const rows = await Promise.allSettled([reserve("t", {uid: "team"}), reserve("f", {uid: "free"})]);
  assert.equal(rows.filter(r => r.status === "fulfilled").length, 1);
  assert.equal((await operatorRef().get()).data().reservedEurMicros, MONTHLY_EUR_MICROS);
  assert.equal((await fundingRef().get()).data().reservedEurMicros, 0);
});
test("denied paid funding cannot fallback, reserve user quota or write a daily counter", async () => {
  await assert.rejects(reserve("missing"), /paid_funding_missing/);
  for (const collection of ["aiPaidRequests", "aiPaidBudgets", "aiPaidTermBudgets", "aiPaidContracts", "aiUsage"])
    assert.equal((await db.collection(`users/A/${collection}`).get()).size, 0);
  assert.equal((await db.collection("aiRequestAdmissions").get()).size, 0);
  assert.equal((await operatorRef().get()).exists, false);
});
test("post-preparation failure rolls financing, both allowance ledgers, admission and daily writes back", async () => {
  await funded(); await assert.rejects(reserve("rollback", {invalidWrite: true}));
  assert.equal((await fundingRef().get()).data().reservedEurMicros, 0);
  assert.equal((await db.collection("users/A/aiPaidRequests").get()).size, 0);
  assert.equal((await db.collection("users/A/aiPaidBudgets").get()).size, 0);
  assert.equal((await db.collection("aiRequestAdmissions").get()).size, 0);
  assert.equal((await db.doc("users/A/aiUsage/day").get()).exists, false);
});
test("legacy shared-pool rejection now rolls already-prepared paid counters back atomically", async () => {
  await operatorRef().set(operator(MONTHLY_EUR_MICROS));
  await assert.rejects(reserve("legacy", {fundingEnabled: false}), /text_monthly_budget_reached/);
  assert.equal((await db.collection("users/A/aiPaidRequests").get()).size, 0);
  assert.equal((await db.collection("users/A/aiPaidBudgets").get()).size, 0);
});
test("refund evidence freezes future reservations and replay does not restore funding", async () => {
  await funded(); await reserve("before");
  assert.equal((await record({uid: "A", proof: {...f.proof, status: "refunded", netEurMicros: 0, observedAtMillis: NOW}})).status, "frozen");
  await funded(); await assert.rejects(reserve("after"), /paid_funding_frozen/);
  assert.equal((await fundingRef().get()).data().reservedEurMicros, RESERVATION_EUR_MICROS);
});
test("global receipt claim prevents cross-account replay and lost-balance refills", async () => {
  await funded(); await db.doc("users/B").set({role: "user"}); await db.doc("users/B/entitlements/ai").set(f.entitlement);
  await assert.rejects(record({uid: "B", proof: f.proof}), /funding_claim_conflict/);
  await fundingRef().delete(); await assert.rejects(funded(), /missing_state/);
  assert.equal((await fundingRef().get()).exists, false);
});
test("account role/plan/pause/deletion changes reject stale choices without new admissions", async () => {
  await funded(); await db.doc("users/A").update({role: "admin"}); await assert.rejects(reserve("role"), /funding_account_changed/);
  await db.doc("users/A").update({role: "user", aiAccessEnabled: false}); await assert.rejects(reserve("paused"), /account_unavailable/);
  await db.doc("users/A").update({aiAccessEnabled: true}); await db.doc("users/A/entitlements/ai").update({plan: "studio"});
  await assert.rejects(reserve("plan"), /paid_entitlement_changed/);
  await db.doc("accountCommerceLifecycle/A").set({status: "deleting"}); await assert.rejects(reserve("deleting"));
  assert.equal((await db.collection("aiRequestAdmissions").get()).size, 0);
});
test("durable admission blocks replays across pool switches and calendar month rollover", async () => {
  await reserve("same", {uid: "team", fundingEnabled: false});
  await assert.rejects(reserve("same", {uid: "team", now: Date.UTC(2026, 2, 1)}), /already_reserved/);
  assert.equal((await db.doc("aiTextRouteBudgets/2026-03").get()).exists, false);
});
test("owner, customer and other clients cannot read/forge/delete net funding, claims or admissions", async () => {
  await funded(); await reserve("private");
  const context = allocationContext(f), targets = [`users/A/aiPaidFunding/${context.termID}`,
    `aiFundingReceiptClaims/${receiptKey(f.period)}`, `aiFundingEvidenceClaims/${hash(`${f.proof.source}:${f.proof.evidenceId}`)}`,
    `aiRequestAdmissions/${hash("A:private")}`];
  for (const [uid, claims] of [["A", {}], ["other", {}], ["owner", {role: "owner"}]]) {
    const client = env.authenticatedContext(uid, claims).firestore();
    for (const p of targets) {
      await assertFails(getDoc(doc(client, p))); await assertFails(setDoc(doc(client, p), {creditedEurMicros: 999999999}));
      await assertFails(deleteDoc(doc(client, p)));
    }
  }
});
test("one net report line cannot be spent as funding for two different purchase receipts", async () => {
  await funded(); const next = fundingFixture({reference: "different-order"});
  await db.doc("users/A/entitlements/ai").set(next.entitlement);
  await assert.rejects(record({uid: "A", proof: next.proof}), /funding_evidence_already_claimed/);
  assert.equal((await db.collection("users/A/aiPaidFunding").get()).size, 1);
});
