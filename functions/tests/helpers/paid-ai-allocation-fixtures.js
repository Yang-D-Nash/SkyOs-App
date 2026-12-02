"use strict";
const START = Date.UTC(2026, 0, 31, 12), NOW = Date.UTC(2026, 1, 10, 12);
function fixture({yearly = false, provider = "app_store", start = START, end, plan = "creator", reference = "receipt-local-1"} = {}) {
  const productId = `${provider}.${plan}.${yearly ? "year" : "month"}`;
  end ??= yearly ? Date.UTC(2027, 0, 31, 12) : Date.UTC(2026, 1, 28, 12);
  const period = {schemaVersion: 1, source: provider === "app_store" ? "apple_signed_transaction" : "google_order",
    provider, productId, purchaseReference: reference, startEpochSeconds: start / 1000, endEpochSeconds: end / 1000,
    currency: "EUR", grossEurMicros: yearly ? 200000000 : 20000000};
  const entitlement = {provider, productId, plan, status: "active", environment: "production", purchaseReference: reference,
    periodStartEpochSeconds: start / 1000, periodEndEpochSeconds: end / 1000, paidAiPeriod: period};
  const multiplier = yearly ? 12 : 1;
  const policy = {enabled: true, schemaVersion: 2, currency: "EUR", revision: "reviewed_2", plans: {[plan]: {
    budgetEurMicros: 1000000, quotas: {text: 100, visual: 5, agent: 0},
    products: [{provider, productId, billingPeriod: yearly ? "yearly" : "monthly", termsVersion: "terms_2", economicsReviewed: true,
      minimumGrossEurMicros: period.grossEurMicros, netRevenueFloorEurMicros: period.grossEurMicros / 2,
      operatingReserveEurMicros: 1000000, termBudgetEurMicros: multiplier * 1000000,
      termQuotas: {text: multiplier * 100, visual: multiplier * 5, agent: 0}}],
    routes: [{kind: "text", provider: "google_vertex", model: "local-fake", minimumReservationEurMicros: 10000}]}}};
  const request = {requestId: "local-req-1", kind: "text", expectedPlan: plan, provider: "google_vertex", model: "local-fake",
    estimateCurrency: "EUR", estimatedUnitMicros: 10000, weight: 1};
  return {policy, entitlement, period, request, now: NOW};
}
function googleOrder(f, token) { return {state: "PROCESSED", orderId: f.entitlement.purchaseReference, purchaseToken: token,
  total: {currencyCode: "EUR", units: String(f.period.grossEurMicros / 1000000), nanos: 0}, lineItems: [{productId: f.entitlement.productId,
    subscriptionDetails: {servicePeriodStartTime: new Date(f.period.startEpochSeconds * 1000).toISOString(),
      servicePeriodEndTime: new Date(f.period.endEpochSeconds * 1000).toISOString(), offerPhaseDetails: {baseDetails: {}}}}]}; }
module.exports = {fixture, googleOrder, START, NOW};
