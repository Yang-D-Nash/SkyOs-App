"use strict";
const {allocationPolicy, aiPolicyFingerprint, reportSummary, fingerprint, integer} = require("./apple-allocation-policy");
const {validateAppleSource} = require("./apple-allocation-source");
function projectOwnerNetReview({report, gate, source, cohorts, policyData, aiPolicy, now, fiscalClaimed = false}) {
  const base = {schemaVersion: 1, currency: "EUR", reportKey: report.reportKey,
    reportMonth: /^20\d{2}-(0[1-9]|1[0-2])$/.test(report.scope?.reportDate || "") ? report.scope.reportDate : "unknown",
    reviewedAtMillis: now, status: "blocked", reason: "source_requires_review", products: []};
  try {
    const policy = allocationPolicy(policyData), policyHash = fingerprint(policy), aiPolicyHash = aiPolicyFingerprint(aiPolicy);
    const summary = reportSummary({report, gate, policy, now, forNewAllocation: !source});
    if (source) for (const productId of policy.productIds) validateAppleSource({source, cohort: cohorts[productId], gate,
      policyData, aiPolicy, reportKey: report.reportKey, productId, now, forNewAllocation: false});
    if (!source && fiscalClaimed) return {...base, reason: "fiscal_source_already_claimed"};
    const allocated = source ? source.allocatedNetEurMicros : 0, limit = source ? source.limitEurMicros : summary.limitEurMicros;
    if (!integer(allocated) || !integer(limit) || allocated > limit) return base;
    return {...base, status: source ? "approved" : "ready", reason: source ? "already_approved" : "approval_required",
      reportHash: report.contentHash, policyHash, aiPolicyHash, policyRevision: policy.revision,
      reportNetEurMicros: summary.netEurMicros, reserveEurMicros: policy.reportReserveEurMicros,
      limitEurMicros: limit, allocatedEurMicros: allocated, remainingEurMicros: limit - allocated,
      validUntilMillis: source ? source.validUntilMillis : summary.validUntilMillis,
      products: policy.productIds.map(productId => ({productId, netEurMicros: summary.netByProduct[productId] || 0,
        limitEurMicros: source ? cohorts[productId].limitEurMicros : Math.max(0, summary.netByProduct[productId] || 0),
        allocatedEurMicros: source ? cohorts[productId].allocatedNetEurMicros : 0}))};
  } catch (error) {
    const reasons = {apple_allocation_policy_unreviewed: "policy_missing_or_unreviewed", apple_allocation_ai_policy_unreviewed: "ai_policy_missing_or_unreviewed",
      apple_allocation_report_age_unverified: "source_too_old_or_invalid_date", apple_allocation_net_unavailable: "net_unavailable",
      apple_allocation_report_unverified: "report_unverified"};
    return {...base, reason: reasons[error.message] || base.reason};
  }
}
module.exports = {projectOwnerNetReview};
