"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const fs = require("node:fs"), path = require("node:path");
const {initializeApp, deleteApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
const {initializeTestEnvironment, assertFails} = require("@firebase/rules-unit-testing");
const {doc, getDoc, setDoc, deleteDoc} = require("firebase/firestore");
const {googleFixture, NOW, TOKEN, target, appleText, appleRow} = require("./helpers/store-net-import-fixtures");
const {createGoogleNetImporter} = require("../src/payments/google-net-import");
const {createAppleNetImporter} = require("../src/payments/apple-net-import");
const {createAppleNetReportStore} = require("../src/payments/apple-net-report-store");
const {parseAppleFinanceReport} = require("../src/payments/apple-finance-report");
const {allocationContext} = require("../src/security/paid-ai-allocation");
const {prepareAiFundingAdmission} = require("../src/security/ai-funding-admission");
const {readAccountWriteLifecycle, recordAccountWriteLifecycle} = require("../src/security/account-commerce-lifecycle");
const {hash} = require("../src/security/paid-ai-period");
let db, app, env, h;
const fundingPath = () => `users/A/aiPaidFunding/${allocationContext(h.f).termID}`;
const input = requestId => ({uid: "A", purchaseToken: TOKEN, requestId});
async function reserve(id) { return db.runTransaction(async transaction => {
  const r = await prepareAiFundingAdmission({transaction, firestore: db, uid: "A", expectedRole: "user", expectedPlan: "creator",
    request: {...h.f.request, requestId: id}, now: NOW, boundedTextRoute: true, fundingEnabled: true, paidPolicyEnabled: true,
    resolveRole: r => r, readAccountWriteLifecycle, recordAccountWriteLifecycle});
  if (!r.allowed) throw Error(r.reason); r.commit(); return r;
}); }
test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(localhost|127\.0\.0\.1):8187$/);
  env = await initializeTestEnvironment({projectId: "demo-skydown-catalog", firestore: {host: "127.0.0.1", port: 8187,
    rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
  app = initializeApp({projectId: "demo-skydown-catalog"}, "store-net-import-local"); db = getFirestore(app);
});
test.beforeEach(async () => {
  await env.clearFirestore(); h = googleFixture(db);
  const b = db.batch(); for (const [p, data] of Object.entries(h.data)) b.set(db.doc(p), data); await b.commit();
});
test.after(async () => { if (db) await db.terminate(); if (app) await deleteApp(app); if (env) await env.cleanup(); });
test("Google actual-shaped net response reaches private funding and AI reservation, without touching operator budget", async () => {
  const importer = createGoogleNetImporter(h.deps);
  const result = await importer(input("google-net")); assert.equal(result.status, "credited");
  assert.equal(result.evidenceLevel, "provider_net_not_bank_payout");
  assert.equal((await db.doc(fundingPath()).get()).data().netEurMicros, 10000000);
  assert.equal((await reserve("funded-generation")).pool, "paid");
  assert.equal((await db.doc(fundingPath()).get()).data().reservedEurMicros, 30000);
  assert.equal((await db.collection("aiTextRouteBudgets").get()).size, 0);
});
test("concurrent repeated import IDs make at most two API calls total and one financial credit", async () => {
  const importer = createGoogleNetImporter(h.deps);
  const rows = await Promise.all([importer(input("same")), importer(input("same")), importer(input("same"))]);
  assert.equal(rows.filter(r => r.credited).length, 1); assert.deepEqual(h.calls, {purchase: 1, order: 1});
  assert.equal((await db.collection("aiFundingReceiptClaims").get()).size, 1);
});
test("distinct repeated import IDs still do not refill a used receipt or lose reservations", async () => {
  const importer = createGoogleNetImporter(h.deps); await importer(input("first")); await reserve("spent");
  assert.equal((await importer(input("again"))).status, "duplicate");
  assert.equal((await db.doc(fundingPath()).get()).data().reservedEurMicros, 30000);
});
test("account deletion while Google API is pending cannot create a balance or resurrect user", async () => {
  const fetch = h.deps.fetchOrder;
  h.deps.fetchOrder = async args => {
    const result = await fetch(args); await db.doc("accountCommerceLifecycle/A").set({status: "deleting"}); await db.doc("users/A").delete(); return result;
  };
  assert.equal((await createGoogleNetImporter(h.deps)(input("deleting"))).status, "review_required");
  assert.equal((await db.doc(fundingPath()).get()).exists, false); assert.equal((await db.doc("users/A").get()).exists, false);
});
test("late Google period response cannot fund a changed canonical term", async () => {
  const fetch = h.deps.fetchOrder;
  h.deps.fetchOrder = async args => {
    const result = await fetch(args); await db.doc("users/A/entitlements/ai").update({"paidAiPeriod.endEpochSeconds": h.f.period.endEpochSeconds - 1}); return result;
  };
  assert.equal((await createGoogleNetImporter(h.deps)(input("changed"))).status, "review_required");
  assert.equal((await db.collection("users/A/aiPaidFunding").get()).size, 0);
});
test("partial refund without a net field freezes existing balance and prevents further model admissions", async () => {
  const importer = createGoogleNetImporter(h.deps); await importer(input("positive")); await reserve("before-refund");
  h.order.state = "PARTIALLY_REFUNDED"; delete h.order.developerRevenueInBuyerCurrency; h.order.lastEventTime = new Date(NOW).toISOString();
  assert.equal((await importer(input("refund"))).status, "frozen");
  assert.equal((await db.doc(fundingPath()).get()).data().netEurMicros, 10000000);
  await assert.rejects(reserve("after-refund"), /paid_funding_frozen/);
});
test("daily API admission budget blocks concurrent excess across Apple and Google, before provider IO", async () => {
  const importer = createGoogleNetImporter({...h.deps, dailyApiLimit: 2});
  const rows = await Promise.allSettled([importer(input("one")), importer(input("two"))]);
  assert.equal(rows.filter(r => r.status === "fulfilled").length, 1); assert.equal(h.calls.order, 1);
  let appleCalls = 0;
  const apple = createAppleNetImporter({enabled: true, db, now: () => NOW, dailyApiLimit: 2, allowedProductIds: ["com.skydown.ai.creator"],
    fetchReport: async () => { appleCalls++; return appleText(); }, stageReport: createAppleNetReportStore({db, now: () => NOW})});
  await assert.rejects(apple({target, requestId: "apple"}), /exhausted_or_invalid/); assert.equal(appleCalls, 0);
});
test("API result committed but journal finish interrupted can be retried safely with a new operation ID", async () => {
  let failFinish = true;
  const wrappedDb = {doc: p => db.doc(p), runTransaction: cb => db.runTransaction(async tx => {
    const originalUpdate = tx.update.bind(tx);
    tx.update = (ref, ...args) => { if (failFinish && ref.path.startsWith("storeNetImportAttempts/")) { failFinish = false; throw Error("simulated interrupted journal"); } return originalUpdate(ref, ...args); };
    return cb(tx);
  })};
  const interrupted = createGoogleNetImporter({...h.deps, db: wrappedDb});
  const first = await interrupted(input("interrupted"));
  assert.equal(first.status, "review_required"); assert.equal((await db.doc(fundingPath()).get()).exists, true);
  assert.equal((await createGoogleNetImporter(h.deps)(input("retry-new-id"))).status, "duplicate");
  assert.equal((await db.doc(fundingPath()).get()).data().reservedEurMicros, 0);
});
test("Apple concurrent same-report imports stage once with no customer credit or aggregate double-count", async () => {
  const apple = createAppleNetImporter({enabled: true, db, now: () => NOW, dailyApiLimit: 20, allowedProductIds: ["com.skydown.ai.creator"],
    fetchReport: async () => appleText(), stageReport: createAppleNetReportStore({db, now: () => NOW})});
  const rows = await Promise.all([apple({target, requestId: "a"}), apple({target, requestId: "b"})]);
  assert.equal(rows.filter(r => r.status === "unallocated_requires_review").length, 1);
  assert.equal((await db.collection("storeProceedsReports").get()).size, 1);
  assert.equal((await db.collection("storeProceedsReportVersions").get()).size, 1);
  assert.equal((await db.collection("aiFundingReceiptClaims").get()).size, 0);
});
test("Apple changed report is held for review and original financial snapshot is not overwritten or summed", async () => {
  const stage = createAppleNetReportStore({db, now: () => NOW});
  const parse = text => parseAppleFinanceReport({text, target, allowedProductIds: ["com.skydown.ai.creator"]});
  const old = parse(appleText()); await stage(old);
  await stage(parse(appleText([appleRow({Quantity: "1", "Extended Partner Share": "2.94"})])));
  const current = (await db.doc(`storeProceedsReports/${old.reportKey}`).get()).data();
  assert.equal(current.status, "changed_requires_review"); assert.equal(current.reportedNetEurMicros, 5880000);
  assert.equal((await db.collection("storeProceedsReportVersions").get()).size, 2);
});
test("private import attempts, API counters and financial reports deny even owner-client access", async () => {
  await createGoogleNetImporter(h.deps)(input("private"));
  const report = parseAppleFinanceReport({text: appleText(), target, allowedProductIds: ["com.skydown.ai.creator"]});
  await createAppleNetReportStore({db, now: () => NOW})(report);
  const version = (await db.collection("storeProceedsReportVersions").get()).docs[0].ref.path;
  const day = new Date(NOW).toISOString().slice(0, 10);
  const targets = [`storeNetImportAttempts/${hash("play_store:private")}`, `storeNetImportBudgets/${day}`, `storeProceedsReports/${report.reportKey}`, version];
  for (const [uid, claims] of [["A", {}], ["other", {}], ["owner", {role: "owner"}]]) {
    const client = env.authenticatedContext(uid, claims).firestore();
    for (const p of targets) { await assertFails(getDoc(doc(client, p))); await assertFails(setDoc(doc(client, p), {reservedApiCalls: 0})); await assertFails(deleteDoc(doc(client, p))); }
  }
});
