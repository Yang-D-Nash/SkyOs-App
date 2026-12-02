"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const {appleAllocationFixture} = require("./helpers/apple-allocation-fixtures");
const {createOwnerNetReviewHandler} = require("../src/payments/owner-net-review-handler");
const {appleRow} = require("./helpers/store-net-import-fixtures");
const request = (data, uid = "owner") => ({auth: {uid}, app: {appId: "local-test-only"}, data});
async function fixture() {
  const h = appleAllocationFixture(); await h.stage(h.report);
  const handle = createOwnerNetReviewHandler(h.deps);
  const inspect = () => handle(request({action: "inspect", reportKey: h.report.reportKey}));
  const approve = (review, patch = {}) => handle(request({...review, action: "approve", requestId: "review-approval",
    acknowledgePooledFinancing: true, acknowledgeNotBankPayout: true, ...patch}));
  return {...h, handle, inspect, approveReview: approve};
}
test("owner review default-off returns unavailable without initializing or reading anything", async () => {
  assert.deepEqual(await createOwnerNetReviewHandler({})({}), {schemaVersion: 1, status: "unavailable"});
});
test("prepared handler requires authenticated App Check context and server-resolved owner", async () => {
  const h = await fixture(), data = {action: "inspect", reportKey: h.report.reportKey};
  await assert.rejects(h.handle({data})); await assert.rejects(h.handle({auth: {uid: "owner"}, data}));
  await assert.rejects(h.handle(request(data, "A")), /owner_required/);
  await assert.rejects(h.handle(request({...data, actorUid: "owner"}, "A")), /client_actor_forbidden/);
  await assert.rejects(h.handle(request({...data, uid: "other"})), /client_actor_forbidden/);
});
test("inspect projects exact private report balances without raw report, vendor, user or financial rows", async () => {
  const h = await fixture(), before = structuredClone([...h.db.data]), r = await h.inspect();
  assert.equal(r.status, "ready"); assert.equal(r.reportNetEurMicros, 5880000); assert.equal(r.remainingEurMicros, 5880000);
  assert.equal(r.products.length, 1); assert.equal(r.products[0].netEurMicros, 5880000);
  assert.equal(r.rows, undefined); assert.equal(r.scope, undefined); assert.equal(r.uid, undefined);
  assert.deepEqual([...h.db.data], before, "inspection makes no journal or credit writes");
  const vector = require("../../scripts/tests/fixtures/owner-net-review.json"); assert.deepEqual(r, vector.review);
});
test("missing unreviewed policy is an explicit block, not a fabricated zero net", async () => {
  const h = await fixture(); h.db.data.delete("adminConfig/appleNetAllocationPolicy");
  const r = await h.inspect(); assert.equal(r.status, "blocked"); assert.equal(r.reason, "policy_missing_or_unreviewed");
  assert.equal(r.reportNetEurMicros, undefined); assert.deepEqual(r.products, []);
});
test("fresh reviewed snapshot approves source once but never credits a customer", async () => {
  const h = await fixture(), r = await h.inspect();
  const a = await h.approveReview(r); assert.equal(a.status, "approved_for_pooled_financing"); assert.equal(a.credited, false);
  assert.equal((await h.approveReview(r)).status, "already_approved");
  assert.equal([...h.db.data.keys()].some(p => p.startsWith("aiFundingReceiptClaims/")), false);
  assert.equal([...h.db.data.keys()].some(p => p.startsWith("aiTextRouteBudgets/")), false);
});
test("snapshot contract rejects stale time, missing acknowledgement and changed economics", async () => {
  const h = await fixture(), r = await h.inspect();
  await assert.rejects(h.approveReview(r, {acknowledgePooledFinancing: false}));
  await assert.rejects(h.approveReview(r, {acknowledgeNotBankPayout: false}));
  await assert.rejects(h.approveReview(r, {reviewedAtMillis: h.clock.now + 1}), /expired/);
  await assert.rejects(h.approveReview(r, {reviewedAtMillis: h.clock.now - 300000}), /expired/);
  h.db.data.set("adminConfig/appleNetAllocationPolicy", {...h.data["adminConfig/appleNetAllocationPolicy"], reportReserveEurMicros: 1});
  await assert.rejects(h.approveReview(r), /review_changed/);
  assert.equal(h.db.data.has(`appleNetAllocationReports/${r.reportKey}`), false);
});
test("new report correction after inspection rejects old approval and subsequent view blocks", async () => {
  const h = await fixture(), r = await h.inspect();
  await h.stage(h.parse([appleRow({"Vendor Identifier": h.f.period.productId, Quantity: "1", "Extended Partner Share": "2.94"})]));
  await assert.rejects(h.approveReview(r)); assert.equal((await h.inspect()).status, "blocked");
});
test("approved inspection shows actual used net and cannot reset the source through approval", async () => {
  const h = await fixture(); await h.approveReview(await h.inspect()); await h.allocate(h.input());
  const r = await h.inspect(); assert.equal(r.status, "approved"); assert.equal(r.allocatedEurMicros, 2940000); assert.equal(r.remainingEurMicros, 2940000);
  await h.approveReview(r, {requestId: "again"}); assert.equal((await h.inspect()).allocatedEurMicros, 2940000);
});
test("existing annual financing remains inspectable after new-source expiry without approving anew", async () => {
  const h = await fixture(); await h.approveReview(await h.inspect()); h.clock.now += 40 * 86400000;
  assert.equal((await h.inspect()).status, "approved");
});
test("changed owner lifecycle blocks old view and old approve intent", async () => {
  const h = await fixture(), r = await h.inspect(); h.db.data.set("accountCommerceLifecycle/owner", {status: "deleting"});
  await assert.rejects(h.inspect()); await assert.rejects(h.approveReview(r));
});
