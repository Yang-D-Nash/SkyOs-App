"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const fs = require("node:fs"), path = require("node:path");
const {initializeApp, deleteApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
const {initializeTestEnvironment, assertFails} = require("@firebase/rules-unit-testing");
const {doc, getDoc, setDoc, deleteDoc} = require("firebase/firestore");
const {appleAllocationFixture} = require("./helpers/apple-allocation-fixtures");
const {appleRow, target} = require("./helpers/store-net-import-fixtures");
const {createAppleNetAllocator} = require("../src/payments/apple-net-allocation");
const {readAccountWriteLifecycle, recordAccountWriteLifecycle} = require("../src/security/account-commerce-lifecycle");
const {cohortKey} = require("../src/payments/apple-allocation-policy");
let db, app, env, h;
const lifecyclePorts = {resolveRole: r => r, readAccountWriteLifecycle, recordAccountWriteLifecycle};
async function seed(options) {
  h = appleAllocationFixture({db, lifecyclePorts, ...options});
  const batch = db.batch(); for (const [p, data] of Object.entries(h.data)) batch.set(db.doc(p), data); await batch.commit();
  await h.stage(h.report);
}
async function ready(options) { await seed(options); await h.approve(h.approval()); }
const sourceRef = () => db.doc(`appleNetAllocationReports/${h.report.reportKey}`);
const fundingRef = () => db.doc(h.fundingPath());
async function secondUser(reference = "receipt-B") {
  const period = {...h.f.period, purchaseReference: reference};
  await db.doc("users/B").set({role: "user", aiAccessEnabled: true});
  await db.doc("users/B/entitlements/ai").set({...h.f.entitlement, purchaseReference: reference, paidAiPeriod: period}); return period;
}
test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(localhost|127\.0\.0\.1):8187$/);
  env = await initializeTestEnvironment({projectId: "demo-skydown-catalog", firestore: {host: "127.0.0.1", port: 8187,
    rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
  app = initializeApp({projectId: "demo-skydown-catalog"}, "apple-allocation-local"); db = getFirestore(app);
});
test.beforeEach(async () => { await env.clearFirestore(); });
test.after(async () => { if (db) await db.terminate(); if (app) await deleteApp(app); if (env) await env.cleanup(); });
test("concurrent source approvals create one pool and never reset it", async () => {
  await seed();
  const rows = await Promise.all([h.approve(h.approval("one")), h.approve(h.approval("two")), h.approve(h.approval("one"))]);
  assert.equal(rows.filter(r => r.status === "approved_for_pooled_financing").length, 1);
  await h.allocate(h.input()); await h.approve(h.approval("after-spent"));
  assert.equal((await sourceRef().get()).data().allocatedNetEurMicros, 2940000);
});
test("two distinct accounts competing for last net slot cannot overdraw report or cohort", async () => {
  await ready({quantity: "1"}); const period = await secondUser();
  const rows = await Promise.allSettled([h.allocate(h.input("A")), h.allocate(h.input("B", "B", period))]);
  assert.equal(rows.filter(r => r.status === "fulfilled").length, 1);
  const source = (await sourceRef().get()).data(); assert.equal(source.allocationCount, 1); assert.equal(source.allocatedNetEurMicros, 2940000);
  const cohort = (await db.doc(`appleNetAllocationCohorts/${cohortKey(h.report.reportKey, h.f.period.productId)}`).get()).data();
  assert.equal(cohort.allocatedNetEurMicros, 2940000); assert.equal((await db.collection("aiFundingReceiptClaims").get()).size, 1);
});
test("concurrent same receipt with same and distinct nonces credits once and preserves later spend", async () => {
  await ready(); const rows = await Promise.all([h.allocate(h.input()), h.allocate(h.input()), h.allocate(h.input("another"))]);
  assert.equal(rows.filter(r => r.credited).length, 1); await h.reserveAi();
  assert.equal((await h.allocate(h.input("later"))).credited, false);
  assert.equal((await fundingRef().get()).data().reservedEurMicros, 30000); assert.equal((await sourceRef().get()).data().allocationCount, 1);
  assert.equal((await db.collection("aiTextRouteBudgets").get()).size, 0);
});
test("correction transaction closes grants and AI admissions, without fake net or rolling back spend", async () => {
  await ready(); await h.allocate(h.input()); await h.reserveAi("before");
  const period = await secondUser();
  await h.stage(h.parse([appleRow({"Vendor Identifier": h.f.period.productId, Quantity: "-1", "Extended Partner Share": "-2.94", "Sale or Return": "R"})]));
  await assert.rejects(h.allocate(h.input("after", "B", period)), /source_unavailable/);
  await assert.rejects(h.reserveAi("after"), /source_requires_review/); await h.stage(h.report);
  await assert.rejects(h.reserveAi("original-replay"), /source_requires_review/);
  assert.equal((await fundingRef().get()).data().allocatedNetEurMicros, 2940000); assert.equal((await fundingRef().get()).data().reservedEurMicros, 30000);
  assert.equal((await db.collection("aiRequestAdmissions").get()).size, 1);
});
test("final write failure atomically rolls back funding, report/cohort debit, receipt and audit", async () => {
  await ready(); const wrapped = {doc: p => db.doc(p), runTransaction: cb => db.runTransaction(async tx => {
    const create = tx.create.bind(tx); tx.create = (ref, data) => create(ref,
      ref.path.startsWith("appleNetAllocationRequests/") ? {...data, simulatedInvalidValue: undefined} : data);
    return cb(tx);
  })};
  await assert.rejects(createAppleNetAllocator({...h.deps, db: wrapped})(h.input()));
  assert.equal((await fundingRef().get()).exists, false); assert.equal((await sourceRef().get()).data().allocationCount, 0);
  for (const collection of ["appleNetAllocations", "aiFundingReceiptClaims", "aiFundingEvidenceClaims", "appleNetAllocationRequests"])
    assert.equal((await db.collection(collection).get()).size, 0);
});
test("missing funding state cannot be reconstructed from a replayed receipt", async () => {
  await ready(); await h.allocate(h.input()); await fundingRef().delete();
  await assert.rejects(h.allocate(h.input("recreate")), /existing_funding_review/);
  assert.equal((await fundingRef().get()).exists, false); assert.equal((await sourceRef().get()).data().allocationCount, 1);
});
test("source fiscal identity blocks a second report key even when title and report month change", async () => {
  await ready(); const other = h.parse([appleRow({"Vendor Identifier": h.f.period.productId, Title: "new-label"})], {...target, reportDate: "2026-02"});
  await h.stage(other); await assert.rejects(h.approve(h.approval("other-source", other)), /fiscal_source_already_claimed/);
  assert.equal((await db.collection("appleNetAllocationReports").get()).size, 1);
});
test("owner role and target lifecycle are read transactionally, never trusted from supplied intent", async () => {
  await ready(); await db.doc("users/owner").update({role: "admin"}); await assert.rejects(h.allocate(h.input()), /owner_required/);
  await db.doc("users/owner").update({role: "owner"}); await db.doc("accountCommerceLifecycle/A").set({status: "deleting"});
  await assert.rejects(h.allocate(h.input())); assert.equal((await fundingRef().get()).exists, false);
});
test("source validity stops new allocations but preserves funded annual term's later monthly window", async () => {
  await ready({yearly: true}); await h.allocate(h.input()); h.clock.now = Date.UTC(2026, 3, 10);
  await assert.rejects(h.allocate(h.input("expired-source")), /source_unavailable/);
  assert.equal((await h.reserveAi("yearly-existing")).pool, "paid"); assert.equal((await fundingRef().get()).data().creditedEurMicros, 12000000);
});
test("AI economics changed under same revision blocks new calls without any operator fallback", async () => {
  await ready(); await h.allocate(h.input());
  await db.doc("adminConfig/aiPaidPolicy").update({"plans.creator.products": [{...h.f.policy.plans.creator.products[0], operatingReserveEurMicros: 1100000}]});
  await assert.rejects(h.reserveAi(), /source_requires_review/);
  assert.equal((await db.collection("aiTextRouteBudgets").get()).size, 0); assert.equal((await db.collection("aiRequestAdmissions").get()).size, 0);
});
test("duplicate retry nonce remains bound when retargeted to another account", async () => {
  await ready(); await h.allocate(h.input()); await h.allocate(h.input("retry")); const period = await secondUser();
  await assert.rejects(h.allocate(h.input("retry", "B", period)), /request_reused/);
  assert.equal((await sourceRef().get()).data().allocationCount, 1);
});
test("all report gates, approvals, source balances, fiscal claims and allocation journals deny direct client access", async () => {
  await ready(); await h.allocate(h.input());
  const collections = ["storeProceedsReportGates", "appleNetAllocationReports", "appleNetAllocationCohorts", "appleNetAllocationApprovals",
    "appleNetAllocations", "appleNetAllocationRequests", "appleNetAllocationPeriodClaims"];
  const targets = [];
  for (const name of collections) for (const d of (await db.collection(name).get()).docs) targets.push(d.ref.path);
  assert(targets.length >= collections.length);
  for (const [uid, claims] of [["A", {}], ["other", {}], ["owner", {role: "owner"}]]) {
    const client = env.authenticatedContext(uid, claims).firestore();
    for (const p of targets) { await assertFails(getDoc(doc(client, p))); await assertFails(setDoc(doc(client, p), {allocatedNetEurMicros: 0})); await assertFails(deleteDoc(doc(client, p))); }
  }
});
