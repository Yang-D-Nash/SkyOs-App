"use strict";
const {hash} = require("./store-net-values");
const integer = n => Number.isSafeInteger(n) && n >= 0;
const positive = n => integer(n) && n > 0;
const stable = v => Array.isArray(v) ? v.map(stable) : v && typeof v === "object" ?
  Object.fromEntries(Object.keys(v).sort().map(k => [k, stable(v[k])])) : v;
const fingerprint = v => hash(JSON.stringify(stable(v)));
function allocationPolicy(value) {
  if (value?.schemaVersion !== 1 || value.enabled !== true || value.currency !== "EUR" ||
      value.mode !== "pooled_verified_same_product" || value.fundingBasis !== "reported_net_not_bank_payout" ||
      typeof value.revision !== "string" || !/^[A-Za-z0-9_-]{1,80}$/.test(value.revision) ||
      typeof value.vendorNumber !== "string" || !/^[0-9]{4,20}$/.test(value.vendorNumber) ||
      !Array.isArray(value.productIds) || !value.productIds.length || value.productIds.length > 16 ||
      value.productIds.some(p => typeof p !== "string" || !p || p.length > 200) || new Set(value.productIds).size !== value.productIds.length ||
      !integer(value.reportReserveEurMicros) || !positive(value.maxReportAllocationEurMicros) ||
      !positive(value.maxSingleAllocationEurMicros) || value.maxSingleAllocationEurMicros > value.maxReportAllocationEurMicros ||
      !positive(value.maxAllocations) || value.maxAllocations > 1000 || !positive(value.maxReportAgeDays) || value.maxReportAgeDays > 366)
    throw Error("apple_allocation_policy_unreviewed");
  return {schemaVersion: 1, enabled: true, currency: "EUR", revision: value.revision, mode: value.mode,
    fundingBasis: value.fundingBasis, vendorNumber: value.vendorNumber, productIds: [...value.productIds].sort(),
    reportReserveEurMicros: value.reportReserveEurMicros, maxReportAllocationEurMicros: value.maxReportAllocationEurMicros,
    maxSingleAllocationEurMicros: value.maxSingleAllocationEurMicros, maxAllocations: value.maxAllocations, maxReportAgeDays: value.maxReportAgeDays};
}
function aiPolicyFingerprint(value) {
  if (value?.schemaVersion !== 2 || value.enabled !== true || value.currency !== "EUR" || typeof value.revision !== "string" ||
      !value.plans || typeof value.plans !== "object" || Array.isArray(value.plans)) throw Error("apple_allocation_ai_policy_unreviewed");
  return fingerprint({schemaVersion: 2, enabled: true, currency: "EUR", revision: value.revision, plans: value.plans});
}
function reportSummary({report, gate, policy, now, forNewAllocation = true}) {
  if (report?.schemaVersion !== 1 || report.source !== "apple_financial_report" || report.fundingAllowed !== false ||
      report.customerAttribution !== "unresolved" || report.payoutConfirmed !== false || report.status !== "unallocated_requires_review" ||
      report.skippedRowCount !== 0 ||
      !/^[a-f0-9]{64}$/.test(report.reportKey || "") || !/^[a-f0-9]{64}$/.test(report.contentHash || "") ||
      gate?.schemaVersion !== 1 || gate.status !== "unallocated" || gate.contentHash !== report.contentHash || gate.reportKey !== report.reportKey ||
      !positive(gate.revision) || report.scope?.vendorNumber !== policy.vendorNumber || report.scope.reportType !== "FINANCIAL" || report.scope.regionCode !== "ZZ" ||
      !Array.isArray(report.rows) || !report.rows.length || report.rows.length > 500 ||
      !Array.isArray(report.scopedProductIds) || gate.productScopeHash !== fingerprint(report.scopedProductIds) ||
      policy.productIds.some(p => !report.scopedProductIds.includes(p))) throw Error("apple_allocation_report_unverified");
  const netByProduct = {}, seen = new Set(); let net = 0, validUntilMillis = Number.MAX_SAFE_INTEGER;
  for (const row of report.rows) {
    if (!/^[a-f0-9]{64}$/.test(row.rowHash || "") || seen.has(row.rowHash) || typeof row.productId !== "string" ||
        !report.scopedProductIds.includes(row.productId) || !Number.isSafeInteger(row.reportedNetMicros)) throw Error("apple_allocation_report_corrupt");
    seen.add(row.rowHash);
    if (row.currency !== "EUR") continue;
    net += row.reportedNetMicros;
    netByProduct[row.productId] = (netByProduct[row.productId] || 0) + row.reportedNetMicros;
    if (!Number.isSafeInteger(net) || !Number.isSafeInteger(netByProduct[row.productId])) throw Error("apple_allocation_amount_overflow");
    const parts = /^(\d{2})\/(\d{2})\/(\d{4})$/.exec(row.endDate || "");
    const end = parts && Date.UTC(Number(parts[3]), Number(parts[1]) - 1, Number(parts[2]));
    const date = new Date(end);
    if (!end || date.getUTCMonth() !== Number(parts[1]) - 1 || date.getUTCDate() !== Number(parts[2]) ||
        !Number.isSafeInteger(now) || end > now || forNewAllocation && now - end >= policy.maxReportAgeDays * 86400000) throw Error("apple_allocation_report_age_unverified");
    validUntilMillis = Math.min(validUntilMillis, end + policy.maxReportAgeDays * 86400000);
  }
  if (net !== report.reportedNetEurMicros || net <= policy.reportReserveEurMicros) throw Error("apple_allocation_net_unavailable");
  return {netEurMicros: net, limitEurMicros: Math.min(net - policy.reportReserveEurMicros, policy.maxReportAllocationEurMicros), netByProduct, validUntilMillis};
}
function fundingAmount(terms, policy) {
  const values = [terms.termBudgetEurMicros, terms.operatingReserveEurMicros, terms.refundReserveEurMicros, terms.netRevenueFloorEurMicros];
  if (!values.every(integer)) throw Error("apple_allocation_reserves_unreviewed");
  const total = terms.termBudgetEurMicros + terms.operatingReserveEurMicros + terms.refundReserveEurMicros;
  const amount = Math.max(total, terms.netRevenueFloorEurMicros);
  if (!positive(amount) || amount > policy.maxSingleAllocationEurMicros) throw Error("apple_allocation_single_limit");
  return amount;
}
const cohortKey = (reportKey, productId) => hash(JSON.stringify([reportKey, productId]));
// Fiscal source identity, independent of title, TSV formatting and the requested report month.
// Conservative: split reports for the same SKU/fiscal window require reconciliation, not another pool.
function reportPeriodKeys(report) {
  const keys = [...new Set(report.rows.map(r => fingerprint({vendor: report.scope.vendorNumber, productId: r.productId,
    startDate: r.startDate, endDate: r.endDate})))];
  if (!keys.length || keys.length > 200) throw Error("apple_allocation_period_claim_limit");
  return keys;
}
module.exports = {allocationPolicy, aiPolicyFingerprint, reportSummary, fundingAmount, fingerprint, cohortKey, integer, reportPeriodKeys};
