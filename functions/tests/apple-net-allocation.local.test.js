"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const {appleAllocationFixture} = require("./helpers/apple-allocation-fixtures");
const {appleRow, target} = require("./helpers/store-net-import-fixtures");
const {createAppleAllocationApproval} = require("../src/payments/apple-allocation-approval");
const {createAppleNetAllocator} = require("../src/payments/apple-net-allocation");
const {allocationPolicy, reportSummary, fundingAmount, fingerprint} = require("../src/payments/apple-allocation-policy");
const {allocationContext} = require("../src/security/paid-ai-allocation");
const {evaluateFundedReservation, receiptKey} = require("../src/security/paid-ai-funding-policy");
const {cohortKey} = require("../src/payments/apple-allocation-policy");
const {hash} = require("../src/security/paid-ai-period");
async function ready(options) { const h = appleAllocationFixture(options); await h.stage(h.report); await h.approve(h.approval()); return h; }
const source = h => h.db.data.get(`appleNetAllocationReports/${h.report.reportKey}`);
const funding = h => h.db.data.get(h.fundingPath());
test("both Apple allocation entry points default off before any IO", async () => {
  assert.equal((await createAppleAllocationApproval({})({})).status, "disabled");
  assert.equal((await createAppleNetAllocator({})({})).status, "disabled");
});
test("policy requires explicit economics and pooled/not-payout basis; absent values never become zero", () => {
  const h = appleAllocationFixture();
  for (const patch of [{reportReserveEurMicros: undefined}, {maxSingleAllocationEurMicros: 0}, {maxAllocations: 1001},
    {maxReportAgeDays: 367}, {mode: "individual_customer_proceeds"}, {fundingBasis: "bank_payout"}, {enabled: false},
    {productIds: [h.f.period.productId, h.f.period.productId]}]) assert.throws(() => allocationPolicy({...h.data["adminConfig/appleNetAllocationPolicy"], ...patch}));
  assert.equal(allocationPolicy(h.data["adminConfig/appleNetAllocationPolicy"]).reportReserveEurMicros, 0);
});
test("approval requires actual owner, lifecycle and both explicit acknowledgements", async () => {
  const h = appleAllocationFixture(); await h.stage(h.report);
  for (const patch of [{actorUid: "team"}, {actorUid: "A"}, {actorUid: "unknown"},
    {acknowledgePooledFinancing: false}, {acknowledgeNotBankPayout: false}, {expectedPolicyRevision: "stale"},
    {expectedReportHash: "a".repeat(64)}, {expectedPolicyHash: "a".repeat(64)}, {expectedAiPolicyHash: "a".repeat(64)},
    {requestId: "bad/id"}]) await assert.rejects(h.approve({...h.approval(), ...patch}));
  h.db.data.set("accountCommerceLifecycle/owner", {status: "deleting"}); await assert.rejects(h.approve(h.approval()));
  assert.equal(source(h), undefined);
});
test("fiscal date corruption, missing gate schema, mismatched totals and unknown net are closed", async () => {
  const h = appleAllocationFixture(); await h.stage(h.report);
  const report = h.db.data.get(`storeProceedsReports/${h.report.reportKey}`), gate = h.db.data.get(`storeProceedsReportGates/${h.report.reportKey}`);
  const policy = allocationPolicy(h.data["adminConfig/appleNetAllocationPolicy"]);
  for (const r of [{...report, reportedNetEurMicros: null}, {...report, reportedNetEurMicros: 0},
    {...report, rows: [{...report.rows[0], endDate: "02/30/2025"}]}, {...report, rows: [...report.rows, report.rows[0]]}])
    assert.throws(() => reportSummary({report: r, gate, policy, now: h.clock.now}));
  assert.throws(() => reportSummary({report, gate: {...gate, schemaVersion: 2}, policy, now: h.clock.now}));
});
test("approved pool credits reserved term budget, not fake per-customer proceeds or operator funds", async () => {
  const h = await ready(); const r = await h.allocate(h.input());
  assert.equal(r.credited, true); assert.equal(funding(h).creditedEurMicros, 1000000);
  assert.equal(funding(h).allocatedNetEurMicros, 2940000); assert.equal(funding(h).netEurMicros, undefined);
  assert.equal(funding(h).fundingBasis, "apple_aggregate_allocation");
  assert.equal(source(h).allocatedNetEurMicros, 2940000);
  assert.equal((await h.reserveAi()).pool, "paid"); assert.equal(funding(h).reservedEurMicros, 30000);
  assert.equal([...h.db.data.keys()].some(p => p.startsWith("aiTextRouteBudgets/")), false);
});
test("pooled funding cannot bypass source verification through the pure reservation policy", async () => {
  const h = await ready(); await h.allocate(h.input());
  const claim = h.db.data.get(`aiFundingReceiptClaims/${receiptKey(h.f.period)}`);
  const r = evaluateFundedReservation({funding: funding(h), claim, uid: "A", context: allocationContext(h.f), amount: 30000, now: h.clock.now});
  assert.equal(r.reason, "paid_funding_source_unverified");
});
test("duplicate approval and allocation preserve spent funding and bind fresh retry nonces", async () => {
  const h = await ready(); await h.allocate(h.input()); await h.reserveAi();
  assert.equal((await h.approve(h.approval("again"))).status, "already_approved");
  assert.equal((await h.allocate(h.input("again"))).status, "duplicate_allocation");
  assert.equal(source(h).allocationCount, 1); assert.equal(source(h).allocatedNetEurMicros, 2940000); assert.equal(funding(h).reservedEurMicros, 30000);
  assert.equal(h.db.data.get(`appleNetAllocationRequests/${hash("owner:again")}`).allocationId, funding(h).appleAllocation.allocationId);
});
test("a retry nonce cannot be retargeted to a different purchase/account", async () => {
  const h = await ready(); await h.allocate(h.input()); await h.allocate(h.input("retry"));
  const period = {...h.f.period, purchaseReference: "receipt-B"};
  h.db.data.set("users/B", {role: "user"}); h.db.data.set("users/B/entitlements/ai", {...h.f.entitlement, purchaseReference: period.purchaseReference, paidAiPeriod: period});
  await assert.rejects(h.allocate(h.input("retry", "B", period)), /request_reused/);
  assert.equal(source(h).allocationCount, 1);
});
test("second receipt for the same current term cannot refill an existing funding balance", async () => {
  const h = await ready(); await h.allocate(h.input());
  h.db.data.delete(h.fundingPath()); await assert.rejects(h.allocate(h.input("refill")), /existing_funding_review/);
  assert.equal(funding(h), undefined); assert.equal(source(h).allocationCount, 1);
});
test("global receipt claim rejects cross-account replay", async () => {
  const h = await ready(); await h.allocate(h.input());
  h.db.data.set("users/B", {role: "user"}); h.db.data.set("users/B/entitlements/ai", h.f.entitlement);
  await assert.rejects(h.allocate(h.input("other", "B")), /existing_funding_review/);
});
test("explicit report reserve and whole term economics cannot be overdrawn", async () => {
  const h = await ready({reserve: 3000000}); await assert.rejects(h.allocate(h.input()), /net_exhausted/);
  assert.equal(source(h).allocatedNetEurMicros, 0); assert.equal(funding(h), undefined);
  assert.throws(() => fundingAmount(allocationContext(h.f).terms, {...allocationPolicy(h.data["adminConfig/appleNetAllocationPolicy"]), maxSingleAllocationEurMicros: 2939999}));
});
test("negative proceeds in another SKU constrain the global pool; foreign currency is not converted", async () => {
  const sku = "app_store.creator.month";
  const h = await ready({products: [sku, "other"], rows: [appleRow({"Vendor Identifier": sku}),
    appleRow({"Vendor Identifier": "other", Quantity: "-2", "Partner Share": "2.00", "Extended Partner Share": "-4.00", "Sale or Return": "R"}),
    appleRow({"Vendor Identifier": sku, "Partner Share Currency": "USD", "Country of Sale": "US"})]});
  assert.equal(source(h).reportNetEurMicros, 1880000); await assert.rejects(h.allocate(h.input()), /net_exhausted/);
});
test("a positive pool cannot lend another SKU's net to a negative target SKU", async () => {
  const sku = "app_store.creator.month";
  const h = await ready({products: [sku, "other"], rows: [appleRow({"Vendor Identifier": "other", "Partner Share": "10.00", "Extended Partner Share": "20.00"}),
    appleRow({"Vendor Identifier": sku, Quantity: "-1", "Partner Share": "1.00", "Extended Partner Share": "-1.00", "Sale or Return": "R"})]});
  await assert.rejects(h.allocate(h.input()), /net_exhausted/);
});
test("corrected report closes new grants and funded AI; replay of original cannot reopen it", async () => {
  const h = await ready(); await h.allocate(h.input()); await h.reserveAi("before");
  const corrected = h.parse([appleRow({"Vendor Identifier": h.f.period.productId, Quantity: "1", "Extended Partner Share": "2.94"})]);
  await h.stage(corrected); await assert.rejects(h.allocate(h.input("after")), /source_unavailable/);
  await assert.rejects(h.reserveAi("after"), /source_requires_review/);
  await h.stage(h.report); await assert.rejects(h.reserveAi("old-replay"), /source_requires_review/);
  assert.equal(funding(h).reservedEurMicros, 30000); assert.equal(source(h).allocatedNetEurMicros, 2940000);
});
test("same policy revision with changed economics cannot silently broaden a funded pool", async () => {
  const h = await ready(); await h.allocate(h.input());
  const policy = structuredClone(h.f.policy); policy.plans.creator.budgetEurMicros++;
  h.db.data.set("adminConfig/aiPaidPolicy", policy);
  await assert.rejects(h.allocate(h.input("changed")), /source_unavailable/);
  await assert.rejects(h.reserveAi("changed"), /source_requires_review/);
  await assert.rejects(h.approve(h.approval("reapprove")), /review_changed|reapproval_forbidden/);
});
test("allocation policy changed without revision also closes the source", async () => {
  const h = await ready(); await h.allocate(h.input());
  h.db.data.set("adminConfig/appleNetAllocationPolicy", {...h.data["adminConfig/appleNetAllocationPolicy"], maxAllocations: 101});
  await assert.rejects(h.reserveAi(), /source_requires_review/);
});
test("stale expected purchase, wrong role, sandbox, other provider and deleting target fail closed", async () => {
  for (const patch of [{status: "inactive"}, {environment: "sandbox"}, {provider: "play_store"}]) {
    const h = await ready(); h.db.data.set("users/A/entitlements/ai", {...h.f.entitlement, ...patch});
    await assert.rejects(h.allocate(h.input())); assert.equal(source(h).allocationCount, 0);
  }
  const h = await ready(); await assert.rejects(h.allocate({...h.input(), expectedPeriod: {...h.f.period, purchaseReference: "old"}}));
  h.db.data.set("users/A", {role: "admin"}); await assert.rejects(h.allocate(h.input()), /target_unavailable/);
  h.db.data.set("users/A", {role: "user"}); h.db.data.set("accountCommerceLifecycle/A", {status: "deleting"}); await assert.rejects(h.allocate(h.input()));
});
test("new allocation expiry is not an artificial expiry of already funded annual terms", async () => {
  const h = await ready({yearly: true}); await h.allocate(h.input()); h.clock.now = Date.UTC(2026, 3, 10);
  await assert.rejects(h.allocate(h.input("late-new")), /source_unavailable/);
  assert.equal((await h.reserveAi("annual-existing")).pool, "paid");
  assert.equal(funding(h).creditedEurMicros, 12000000);
});
test("changed/faked allocation audit or binding blocks subsequent consumption", async () => {
  const h = await ready(); await h.allocate(h.input());
  const a = funding(h).appleAllocation;
  const row = h.db.data.get(`appleNetAllocations/${a.allocationId}`); row.uidHash = hash("other");
  h.db.data.set(`appleNetAllocations/${a.allocationId}`, row); await assert.rejects(h.reserveAi(), /source_invalid/);
});
test("same fiscal source under a different report month cannot create a second money pool", async () => {
  const h = await ready();
  const other = h.parse([appleRow({"Vendor Identifier": h.f.period.productId, Title: "different-title"})], {...target, reportDate: "2026-02"});
  await h.stage(other); await assert.rejects(h.approve(h.approval("different-month", other)), /fiscal_source_already_claimed/);
});
test("failure at final journal write rolls back source, funding, claims and audits", async () => {
  const h = await ready(), wrapped = {doc: p => h.db.doc(p), runTransaction: cb => h.db.runTransaction(tx => {
    const create = tx.create; tx.create = (ref, value) => {
      if (ref.path.startsWith("appleNetAllocationRequests/")) throw Error("simulated journal failure"); return create(ref, value);
    }; return cb(tx);
  })};
  await assert.rejects(createAppleNetAllocator({...h.deps, db: wrapped})(h.input()), /simulated journal/);
  assert.equal(funding(h), undefined); assert.equal(source(h).allocationCount, 0);
  assert.equal([...h.db.data.keys()].filter(p => p.startsWith("aiFundingReceiptClaims/")).length, 0);
  assert.equal(h.db.data.get(`appleNetAllocationCohorts/${cohortKey(h.report.reportKey, h.f.period.productId)}`).allocatedNetEurMicros, 0);
});
test("fingerprint ignores object key order but pins values; unreviewed reserves cannot mint funding", () => {
  assert.equal(fingerprint({a: 1, b: {c: 2}}), fingerprint({b: {c: 2}, a: 1}));
  const h = appleAllocationFixture(); assert.throws(() => fundingAmount({...allocationContext(h.f).terms, refundReserveEurMicros: undefined}, allocationPolicy(h.data["adminConfig/appleNetAllocationPolicy"])));
});
test("a report that skipped unreviewed products cannot approve a potentially incomplete net pool", async () => {
  const h = appleAllocationFixture(), other = h.parse([appleRow({"Vendor Identifier": h.f.period.productId}), appleRow({"Vendor Identifier": "unknown-product"})]);
  await h.stage(other); await assert.rejects(h.approve(h.approval("incomplete", other)), /report_unverified/);
});
test("changed policy contents between review and approval require a new reviewed fingerprint", async () => {
  const h = appleAllocationFixture(); await h.stage(h.report);
  h.db.data.set("adminConfig/appleNetAllocationPolicy", {...h.data["adminConfig/appleNetAllocationPolicy"], reportReserveEurMicros: 1});
  await assert.rejects(h.approve(h.approval()), /review_changed/); assert.equal(source(h), undefined);
});
test("approval failure does not leave claimed fiscal periods or a partially initialized pool", async () => {
  const h = appleAllocationFixture(); await h.stage(h.report);
  const wrapped = {doc: p => h.db.doc(p), runTransaction: cb => h.db.runTransaction(tx => {
    const create = tx.create; tx.create = (ref, value) => {
      if (ref.path.startsWith("appleNetAllocationApprovals/")) throw Error("simulated approval failure"); return create(ref, value);
    }; return cb(tx);
  })};
  await assert.rejects(createAppleAllocationApproval({...h.deps, db: wrapped})(h.approval()), /simulated approval/);
  assert.equal(source(h), undefined); assert.equal([...h.db.data.keys()].some(p => p.startsWith("appleNetAllocationPeriodClaims/")), false);
  assert.equal((await h.approve(h.approval())).status, "approved_for_pooled_financing");
});
test("approved allocation-count ceiling cannot be bypassed by a new receipt and nonce", async () => {
  const h = appleAllocationFixture(); h.data["adminConfig/appleNetAllocationPolicy"].maxAllocations = 1;
  h.db.data.set("adminConfig/appleNetAllocationPolicy", h.data["adminConfig/appleNetAllocationPolicy"]);
  await h.stage(h.report); await h.approve(h.approval()); await h.allocate(h.input());
  const period = {...h.f.period, purchaseReference: "another-receipt"};
  h.db.data.set("users/B", {role: "user"}); h.db.data.set("users/B/entitlements/ai", {...h.f.entitlement, purchaseReference: period.purchaseReference, paidAiPeriod: period});
  await assert.rejects(h.allocate(h.input("over-count", "B", period)), /net_exhausted/);
  assert.equal(source(h).allocatedNetEurMicros, 2940000);
});
