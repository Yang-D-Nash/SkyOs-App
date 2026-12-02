"use strict";
const {fundingFixture, initial, memory, ports, NOW} = require("./ai-funding-fixtures");
const {target, appleRow, appleText} = require("./store-net-import-fixtures");
const {parseAppleFinanceReport} = require("../../src/payments/apple-finance-report");
const {createAppleNetReportStore} = require("../../src/payments/apple-net-report-store");
const {createAppleAllocationApproval} = require("../../src/payments/apple-allocation-approval");
const {createAppleNetAllocator} = require("../../src/payments/apple-net-allocation");
const {allocationContext} = require("../../src/security/paid-ai-allocation");
const {prepareAiFundingAdmission} = require("../../src/security/ai-funding-admission");
const {allocationPolicy, fingerprint, aiPolicyFingerprint} = require("../../src/payments/apple-allocation-policy");
function appleAllocationFixture({db: external, lifecyclePorts, yearly = false, quantity = "2", reserve = 0, rows, products} = {}) {
  const f = fundingFixture({yearly}), clock = {now: NOW};
  const price = yearly ? "20.00" : "2.94", floor = yearly ? 20000000 : 2940000;
  f.policy.plans.creator.products[0].netRevenueFloorEurMicros = floor;
  const policy = {schemaVersion: 1, enabled: true, currency: "EUR", revision: "local_review_1",
    mode: "pooled_verified_same_product", fundingBasis: "reported_net_not_bank_payout", vendorNumber: target.vendorNumber,
    productIds: products || [f.period.productId], reportReserveEurMicros: reserve,
    maxReportAllocationEurMicros: 100000000, maxSingleAllocationEurMicros: 20000000, maxAllocations: 100, maxReportAgeDays: 30};
  const data = {...initial(f), "users/owner": {role: "owner"}, "adminConfig/appleNetAllocationPolicy": policy};
  const db = external || memory(data), p = lifecyclePorts || ports(db);
  const deps = {enabled: true, db, now: () => clock.now, resolveRole: r => r,
    readLifecycle: p.readAccountWriteLifecycle, recordLifecycle: p.recordAccountWriteLifecycle};
  const parse = (rs, reportTarget = target) => parseAppleFinanceReport({target: reportTarget, allowedProductIds: policy.productIds, text: appleText(rs)});
  const report = parse(rows || [appleRow({"Vendor Identifier": f.period.productId, Quantity: quantity,
    "Partner Share": price, "Extended Partner Share": (Number(quantity) * Number(price)).toFixed(2)})]);
  const stage = createAppleNetReportStore({db, now: deps.now});
  const approve = createAppleAllocationApproval(deps), allocate = createAppleNetAllocator(deps);
  const approval = (requestId = "approve", r = report) => ({actorUid: "owner", reportKey: r.reportKey,
    expectedReportHash: r.contentHash, expectedPolicyRevision: policy.revision, requestId,
    expectedPolicyHash: fingerprint(allocationPolicy(policy)), expectedAiPolicyHash: aiPolicyFingerprint(f.policy),
    acknowledgePooledFinancing: true, acknowledgeNotBankPayout: true});
  const input = (requestId = "allocate", uid = "A", period = f.period) => ({actorUid: "owner", uid,
    reportKey: report.reportKey, expectedReportHash: report.contentHash, expectedPeriod: period, requestId});
  const reserveAi = (id = "generate", uid = "A") => db.runTransaction(async transaction => {
    const r = await prepareAiFundingAdmission({transaction, firestore: db, uid, expectedRole: "user", expectedPlan: "creator",
      request: {...f.request, requestId: id}, now: clock.now, boundedTextRoute: true, fundingEnabled: true, paidPolicyEnabled: true, ...p});
    if (!r.allowed) throw Error(r.reason); r.commit(); return r;
  });
  const fundingPath = uid => `users/${uid || "A"}/aiPaidFunding/${allocationContext(f).termID}`;
  return {f, data, db, deps, clock, report, parse, stage, approve, allocate, approval, input, reserveAi, fundingPath};
}
module.exports = {appleAllocationFixture};
