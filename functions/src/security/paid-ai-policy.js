"use strict";
const {createHash} = require("node:crypto");
const integer = value => typeof value === "number" && Number.isSafeInteger(value) && value >= 0;
const fail = reason => ({allowed: false, reason});
const key = value => createHash("sha256").update(value).digest("hex");

/** Only server-derived canonical store periods; never infer a month from the device clock. */
function paidAiWindow(entitlement, now) {
  if (!integer(entitlement?.periodStartEpochSeconds) || !integer(entitlement?.periodEndEpochSeconds)) return null;
  const start = entitlement?.periodStartEpochSeconds * 1000;
  const end = entitlement?.periodEndEpochSeconds * 1000;
  if (!integer(now) || !integer(start) || !integer(end) || start <= 0 || start > now || end <= now || end <= start)
    return null;
  if (end - start > 32 * 86400000) return null; // This policy sells monthly periods, not unpriced annual use.
  if (!['app_store','play_store','stripe'].includes(entitlement.provider) || entitlement.status !== 'active' ||
      typeof entitlement.productId !== 'string' || !entitlement.productId) return null;
  if (!['production','live'].includes(String(entitlement.environment || '').toLowerCase())) return null;
  // Shared time window avoids a fresh budget on a same-period upgrade or product switch.
  return {id:key(`${start}:${end}`),startMillis:start,endMillis:end};
}

function evaluatePaidAiReservation({policy, entitlement, ledger, priorRequest, kind, requestId,
  estimatedUnitMicros, estimateCurrency, expectedPlan, provider, model, weight = 1, now}) {
  if (policy?.enabled !== true) return {allowed: true, disabled: true};
  if (policy.schemaVersion !== 1 || policy.currency !== 'EUR' || typeof policy.revision !== 'string' ||
      !/^[a-zA-Z0-9_-]{1,80}$/.test(policy.revision)) return fail('paid_policy_invalid');
  const window = paidAiWindow(entitlement, now);
  if (!window) return fail('paid_period_unverified');
  if (expectedPlan !== entitlement.plan) return fail('paid_entitlement_changed');
  if (entitlement.policyRevision !== policy.revision) return fail('paid_terms_migration_required');
  const plan = policy.plans?.[entitlement.plan];
  if (!['creator','studio'].includes(entitlement.plan) || !plan || !Array.isArray(plan.productIds) ||
      !plan.productIds.includes(entitlement.productId)) return fail('paid_product_not_configured');
  if (!integer(plan.budgetEurMicros) || plan.budgetEurMicros <= 0 ||
      !['text','visual','agent'].every(k=>integer(plan.quotas?.[k]))) return fail('paid_policy_invalid');
  if (!['text','visual','agent'].includes(kind) || typeof requestId !== 'string' ||
      !/^[a-zA-Z0-9_.:-]{1,120}$/.test(requestId)) return fail('paid_request_invalid');
  if (plan.quotas[kind] === 0) return fail('paid_period_quota_reached');
  const route = Array.isArray(plan.routes) ? plan.routes.find(row=>row.kind===kind && row.provider===provider && row.model===model) : null;
  if (!route || !integer(route.minimumReservationEurMicros) || route.minimumReservationEurMicros<=0)
    return fail('paid_route_not_priced');
  if (priorRequest) return fail('paid_request_already_reserved');
  if (estimateCurrency !== 'EUR' || !integer(estimatedUnitMicros) || estimatedUnitMicros <= 0 ||
      !integer(weight) || weight <= 0 || weight > 100) return fail('paid_estimate_unverified');
  const reservation = Math.max(estimatedUnitMicros,route.minimumReservationEurMicros) * weight;
  if (!Number.isSafeInteger(reservation)) return fail('paid_estimate_unverified');
  const existing = ledger || {schemaVersion:1,currency:'EUR',windowId:window.id,counts:{text:0,visual:0,agent:0},reservedEurMicros:0};
  if (existing.schemaVersion !== 1 || existing.currency !== 'EUR' || existing.windowId !== window.id ||
      !integer(existing.reservedEurMicros) || !['text','visual','agent'].every(k=>integer(existing.counts?.[k])))
    return fail('paid_ledger_invalid');
  const count = existing.counts[kind] + weight;
  const reserved = existing.reservedEurMicros + reservation;
  if (!Number.isSafeInteger(count) || !Number.isSafeInteger(reserved)) return fail('paid_ledger_invalid');
  if (count > plan.quotas[kind]) return fail('paid_period_quota_reached');
  if (reserved > plan.budgetEurMicros) return fail('paid_period_budget_reached');
  return {allowed:true,disabled:false,window,requestKey:key(requestId),
    ledger:{schemaVersion:1,currency:'EUR',windowId:window.id,startMillis:window.startMillis,endMillis:window.endMillis,
      policyRevision:policy.revision,reservedEurMicros:reserved,counts:{...existing.counts,[kind]:count}},
    reservation:{schemaVersion:1,windowId:window.id,policyRevision:policy.revision,kind,weight,
      reservedEurMicros:reservation,currency:'EUR',state:'reserved',createdAtMillis:now},
    remainingUnits:plan.quotas[kind]-count,remainingEurMicros:plan.budgetEurMicros-reserved};
}

function paidAiDenial(reason) {
  if (['paid_request_already_reserved','text_request_already_reserved'].includes(reason)) return {code:'already-exists',
    message:'Diese KI-Anfrage wurde bereits angenommen. Es wird kein zweiter kostenpflichtiger Lauf gestartet.'};
  if (['paid_period_quota_reached','paid_period_budget_reached','paid_funding_exhausted','text_monthly_budget_reached'].includes(reason)) return {code:'resource-exhausted',
    message:'Dein KI-Kontingent für diesen Abo-Zeitraum ist aufgebraucht. Gespeicherte Inhalte bleiben erhalten.'};
  return {code:'failed-precondition',message:'Dein KI-Abo muss vor der nächsten kostenpflichtigen Anfrage sicher abgeglichen werden.'};
}

module.exports = {paidAiWindow,evaluatePaidAiReservation,paidRequestKey:key,paidAiDenial};
