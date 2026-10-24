"use strict";

// Pure, SDK-independent admission arithmetic. All monetary values are integer EUR micros.
// Caller must read authoritative policy/usage and persist a reservation atomically.
const amount = value => Number.isSafeInteger(value) && value >= 0;
const positive = value => amount(value) && value > 0;

function evaluateAutomationAdmission({policy, usage, entitlement, estimate}) {
  const deny = reason => ({allowed: false, reason});
  if (!policy || policy.enabled !== true) return deny("automation_paused");
  if (!entitlement || entitlement.canAutomate !== true) return deny("automation_not_entitled");
  if (policy.currency !== "EUR" || estimate?.currency !== "EUR") return deny("currency_unverified");
  if (policy.provider !== "activepieces" || policy.plan !== "free") return deny("provider_plan_unverified");
  if (!Number.isSafeInteger(policy.revision) || policy.revision < 1 ||
      !positive(policy.dailyRunLimit) || !positive(policy.monthlyBudgetMicros) ||
      !positive(policy.maxRunEstimateMicros) || !positive(policy.maxConcurrentRuns) ||
      !amount(policy.safetyBufferMicros) || policy.safetyBufferMicros >= policy.monthlyBudgetMicros) {
    return deny("policy_incomplete");
  }
  if (!usage || !amount(usage.dailyReservedRuns) || !amount(usage.monthlyCommittedMicros) ||
      !amount(usage.activeRuns) || usage.policyRevision !== policy.revision) return deny("usage_unverified");
  if (!estimate || !positive(estimate.totalMicros) || estimate.sourceVerified !== true) {
    return deny("cost_estimate_missing");
  }
  if (estimate.totalMicros > policy.maxRunEstimateMicros) return deny("run_cost_limit");
  if (usage.dailyReservedRuns >= policy.dailyRunLimit) return deny("daily_run_limit");
  if (usage.activeRuns >= policy.maxConcurrentRuns) return deny("concurrency_limit");
  const next = usage.monthlyCommittedMicros + estimate.totalMicros;
  const ceiling = policy.monthlyBudgetMicros - policy.safetyBufferMicros;
  if (!Number.isSafeInteger(next) || next > ceiling) return deny("monthly_budget_limit");
  return {allowed: true, reason: "reserved", reservationMicros: estimate.totalMicros,
    nextMonthlyCommittedMicros: next, nextDailyReservedRuns: usage.dailyReservedRuns + 1,
    nextActiveRuns: usage.activeRuns + 1, remainingMicros: ceiling - next,
    policyRevision: policy.revision};
}

// Net receipts must be supplied after verified taxes/store fees/refunds; do not infer them.
function evaluateSubscriptionContribution({netReceiptsMicros, costs, minimumContributionMicros}) {
  const fields = ["ai", "firebase", "activepieces", "support", "refundReserve"];
  const missing = fields.filter(key => !amount(costs?.[key]));
  if (!amount(netReceiptsMicros)) missing.push("netReceiptsMicros");
  if (!amount(minimumContributionMicros)) missing.push("minimumContributionMicros");
  if (missing.length) return {calculable: false, missing};
  const total = fields.reduce((sum, key) => sum + costs[key], 0);
  if (!Number.isSafeInteger(total)) return {calculable: false, missing: ["cost_sum_overflow"]};
  const contribution = netReceiptsMicros - total;
  return {calculable: true, totalCostMicros: total, contributionMicros: contribution,
    meetsTarget: contribution >= minimumContributionMicros, finalProfit: false};
}

module.exports = {evaluateAutomationAdmission, evaluateSubscriptionContribution};
