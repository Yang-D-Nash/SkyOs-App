"use strict";
const {allocationWindow, verifiedPaidPeriod, hash} = require("./paid-ai-period");
const {resolvePaidTerms, termId, kinds} = require("./paid-ai-terms");
const {isDeepStrictEqual} = require("node:util");
const integer = n => Number.isSafeInteger(n) && n >= 0;
const fail = reason => ({allowed: false, reason});
function allocationContext({policy, entitlement, anchor, now}) {
  const period = verifiedPaidPeriod(entitlement, now);
  if (!period) return fail("paid_period_unverified");
  const terms = resolvePaidTerms(policy, entitlement, period);
  if (!terms) return fail("paid_terms_unpriced");
  if (anchor && (anchor.schemaVersion !== 2 || anchor.currency !== "EUR" || !integer(anchor.anchorEpochSeconds) || anchor.anchorEpochSeconds <= 0))
    return fail("paid_anchor_invalid");
  const nextAnchor = anchor || {schemaVersion: 2, currency: "EUR", anchorEpochSeconds: period.startEpochSeconds};
  const window = allocationWindow(nextAnchor.anchorEpochSeconds, now);
  if (!window) return fail("paid_anchor_invalid");
  return {allowed: true, period, terms, anchor: nextAnchor, window, termID: termId(period)};
}
function evaluateAllocation({context, priorTerms, monthly, termLedger, priorRequest, request, now}) {
  if (!context.allowed) return context;
  const {window, terms, termID} = context;
  if (priorTerms && !isDeepStrictEqual(priorTerms, terms)) return fail("paid_terms_migration_required");
  if (request.expectedPlan !== terms.plan) return fail("paid_entitlement_changed");
  if (typeof request.requestId !== "string" || !/^[a-zA-Z0-9_.:-]{1,120}$/.test(request.requestId) || !kinds.includes(request.kind)) return fail("paid_request_invalid");
  if (priorRequest) return fail("paid_request_already_reserved");
  const route = terms.routes.find(r => r.kind === request.kind && r.provider === request.provider && r.model === request.model);
  if (!route) return fail("paid_route_not_priced");
  if (request.estimateCurrency !== "EUR" || !integer(request.estimatedUnitMicros) || request.estimatedUnitMicros === 0 ||
      !integer(request.weight) || request.weight < 1 || request.weight > 100) return fail("paid_estimate_unverified");
  const amount = Math.max(request.estimatedUnitMicros, route.minimumReservationEurMicros) * request.weight;
  if (!Number.isSafeInteger(amount)) return fail("paid_estimate_unverified");
  function add(existing, id, budget, quotas) {
    const base = existing || {schemaVersion: 2, currency: "EUR", windowId: id, reservedEurMicros: 0, counts: {text: 0, visual: 0, agent: 0}};
    if (base.schemaVersion !== 2 || base.currency !== "EUR" || base.windowId !== id || !integer(base.reservedEurMicros) ||
        !kinds.every(k => integer(base.counts?.[k]))) return fail("paid_ledger_invalid");
    const spent = base.reservedEurMicros + amount, count = base.counts[request.kind] + request.weight;
    if (!Number.isSafeInteger(spent) || !Number.isSafeInteger(count)) return fail("paid_ledger_invalid");
    if (count > quotas[request.kind]) return fail("paid_period_quota_reached");
    if (spent > budget) return fail("paid_period_budget_reached");
    return {allowed: true, value: {...base, reservedEurMicros: spent, counts: {...base.counts, [request.kind]: count}}};
  }
  const m = add(monthly, window.id, terms.budgetEurMicros, terms.quotas);
  if (!m.allowed) return m;
  const t = add(termLedger, termID, terms.termBudgetEurMicros, terms.termQuotas);
  if (!t.allowed) return t;
  return {allowed: true, disabled: false, window, requestKey: hash(request.requestId),
    ledger: {...m.value, startMillis: window.startMillis, endMillis: window.endMillis}, termLedger: t.value,
    reservation: {schemaVersion: 2, windowId: window.id, termId: termID, policyRevision: terms.revision,
      kind: request.kind, weight: request.weight, reservedEurMicros: amount, currency: "EUR", state: "reserved", createdAtMillis: now},
    remainingUnits: Math.min(terms.quotas[request.kind] - m.value.counts[request.kind], terms.termQuotas[request.kind] - t.value.counts[request.kind]),
    remainingEurMicros: Math.min(terms.budgetEurMicros - m.value.reservedEurMicros, terms.termBudgetEurMicros - t.value.reservedEurMicros)};
}
module.exports = {allocationContext, evaluateAllocation};
