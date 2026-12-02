"use strict";
const {hash} = require("./paid-ai-period");
const integer = n => Number.isSafeInteger(n) && n >= 0;
const positive = n => integer(n) && n > 0;
const kinds = ["text", "visual", "agent"];
function resolvePaidTerms(policy, entitlement, period) {
  if (policy?.schemaVersion !== 2 || policy.enabled !== true || policy.currency !== "EUR" ||
      typeof policy.revision !== "string" || !/^[a-zA-Z0-9_-]{1,80}$/.test(policy.revision) || !["creator", "studio"].includes(entitlement.plan)) return null;
  const plan = policy.plans?.[entitlement.plan];
  if (!plan || !Array.isArray(plan.products)) return null;
  const matches = plan.products.filter(p => p?.provider === period.provider && p?.productId === period.productId);
  if (matches.length !== 1) return null;
  const product = matches[0], multiplier = product.billingPeriod === "monthly" ? 1 : product.billingPeriod === "yearly" ? 12 : 0;
  const duration = period.endEpochSeconds - period.startEpochSeconds;
  if (!multiplier || duration > (multiplier === 1 ? 32 : 367) * 86400 || (multiplier === 12 && duration <= 32 * 86400) ||
      typeof product.termsVersion !== "string" || !/^[a-zA-Z0-9_-]{1,80}$/.test(product.termsVersion) ||
      product.economicsReviewed !== true || !positive(product.minimumGrossEurMicros) || period.grossEurMicros < product.minimumGrossEurMicros ||
      !positive(product.netRevenueFloorEurMicros) || product.netRevenueFloorEurMicros > product.minimumGrossEurMicros ||
      !integer(product.operatingReserveEurMicros) || !positive(plan.budgetEurMicros) || !positive(product.termBudgetEurMicros) ||
      !Number.isSafeInteger(plan.budgetEurMicros * multiplier) || product.termBudgetEurMicros > plan.budgetEurMicros * multiplier ||
      product.termBudgetEurMicros > product.netRevenueFloorEurMicros - product.operatingReserveEurMicros ||
      !kinds.every(k => integer(plan.quotas?.[k]) && integer(product.termQuotas?.[k]) &&
        Number.isSafeInteger(plan.quotas[k] * multiplier) && product.termQuotas[k] <= plan.quotas[k] * multiplier) ||
      !Array.isArray(plan.routes) || plan.routes.length === 0) return null;
  const routes = [];
  for (const r of plan.routes) {
    if (!kinds.includes(r?.kind) || typeof r.provider !== "string" || !r.provider || typeof r.model !== "string" || !r.model ||
        !positive(r.minimumReservationEurMicros) || routes.some(p => p.kind === r.kind && p.provider === r.provider && p.model === r.model)) return null;
    routes.push({kind: r.kind, provider: r.provider, model: r.model, minimumReservationEurMicros: r.minimumReservationEurMicros});
  }
  return {schemaVersion: 2, currency: "EUR", revision: policy.revision, termsVersion: product.termsVersion,
    plan: entitlement.plan, provider: period.provider, productId: period.productId, billingPeriod: product.billingPeriod,
    budgetEurMicros: plan.budgetEurMicros, quotas: Object.fromEntries(kinds.map(k => [k, plan.quotas[k]])), routes,
    termBudgetEurMicros: product.termBudgetEurMicros, termQuotas: Object.fromEntries(kinds.map(k => [k, product.termQuotas[k]])),
    minimumGrossEurMicros: product.minimumGrossEurMicros, netRevenueFloorEurMicros: product.netRevenueFloorEurMicros,
    operatingReserveEurMicros: product.operatingReserveEurMicros,
    ...(integer(product.refundReserveEurMicros) ? {refundReserveEurMicros: product.refundReserveEurMicros} : {})};
}
const termId = p => hash(JSON.stringify([p.provider, p.productId, p.purchaseReference, p.startEpochSeconds, p.endEpochSeconds]));
module.exports = {resolvePaidTerms, termId, kinds};
