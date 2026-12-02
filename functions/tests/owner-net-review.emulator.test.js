"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const fs = require("node:fs"), path = require("node:path");
const {initializeApp, deleteApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
const {initializeTestEnvironment} = require("@firebase/rules-unit-testing");
const {appleAllocationFixture} = require("./helpers/apple-allocation-fixtures");
const {createOwnerNetReviewHandler} = require("../src/payments/owner-net-review-handler");
const {readAccountWriteLifecycle, recordAccountWriteLifecycle} = require("../src/security/account-commerce-lifecycle");
let db, app, env, h, handle;
const request = (data, uid = "owner") => ({auth: {uid}, app: {appId: "local-emulator-only"}, data});
const inspect = () => handle(request({action: "inspect", reportKey: h.report.reportKey}));
const approve = (r, requestId) => handle(request({...r, action: "approve", requestId, acknowledgePooledFinancing: true, acknowledgeNotBankPayout: true}));
test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(localhost|127\.0\.0\.1):8187$/);
  env = await initializeTestEnvironment({projectId: "demo-skydown-catalog", firestore: {host: "127.0.0.1", port: 8187,
    rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
  app = initializeApp({projectId: "demo-skydown-catalog"}, "owner-net-review-local"); db = getFirestore(app);
});
test.beforeEach(async () => {
  await env.clearFirestore(); h = appleAllocationFixture({db, lifecyclePorts: {resolveRole: r => r, readAccountWriteLifecycle, recordAccountWriteLifecycle}});
  const batch = db.batch(); for (const [p, data] of Object.entries(h.data)) batch.set(db.doc(p), data); await batch.commit();
  await h.stage(h.report); handle = createOwnerNetReviewHandler(h.deps);
});
test.after(async () => { if (db) await db.terminate(); if (app) await deleteApp(app); if (env) await env.cleanup(); });
test("owner report listing is bounded, server-projected and does not create approvals", async () => {
  for (let i = 0; i < 15; i++) await db.doc(`storeProceedsReports/${String(i).padStart(64, "0")}`).set({
    scope: {reportDate: "2026-01"}, status: "unallocated_requires_review", receivedAtMillis: h.clock.now + i + 1,
    privateRawData: "this must never enter the response"});
  const result = await handle(request({action: "list"})); assert.equal(result.limitedTo, 10); assert.equal(result.reports.length, 10);
  assert.deepEqual(Object.keys(result.reports[0]).sort(), ["reportKey", "reportMonth", "status"]);
  assert.equal((await db.collection("appleNetAllocationReports").get()).size, 0);
  await assert.rejects(handle(request({action: "list"}, "A")), /owner_required/);
});
test("projected review reaches atomic approval with parallel repeats and no customer funding", async () => {
  const r = await inspect(); assert.equal(r.status, "ready");
  const result = await Promise.all([approve(r, "same"), approve(r, "same"), approve(r, "different")]);
  assert.equal(result.filter(a => a.status === "approved_for_pooled_financing").length, 1);
  assert.equal((await inspect()).status, "approved"); assert.equal((await db.collection("appleNetAllocationReports").get()).size, 1);
  assert.equal((await db.collection("aiFundingReceiptClaims").get()).size, 0);
});
test("stale review after actual policy change cannot mint a pool or fill unknown net with zero", async () => {
  const r = await inspect(); await db.doc("adminConfig/appleNetAllocationPolicy").update({reportReserveEurMicros: 1});
  await assert.rejects(approve(r, "stale"), /review_changed/);
  await db.doc("adminConfig/appleNetAllocationPolicy").delete(); const blocked = await inspect();
  assert.equal(blocked.status, "blocked"); assert.equal(blocked.reportNetEurMicros, undefined);
  assert.equal((await db.collection("appleNetAllocationReports").get()).size, 0);
});
test("owner role revoked between review and approval blocks mutation and subsequent reads", async () => {
  const r = await inspect(); await db.doc("users/owner").update({role: "admin"});
  await assert.rejects(approve(r, "old-owner"), /owner_required/); await assert.rejects(inspect(), /owner_required/);
  assert.equal((await db.collection("appleNetAllocationReports").get()).size, 0);
});
