"use strict";
const {hash} = require("./paid-ai-period");
const integer = n => Number.isSafeInteger(n) && n >= 0;
const fail = reason => ({allowed: false, reason});
const receiptKey = p => hash(JSON.stringify([p.provider, p.purchaseReference]));
function normalizeFundingProof(proof, period, now) {
  if (proof?.schemaVersion !== 1 || proof.currency !== "EUR" ||
      !["apple_financial_report", "google_reconciled_proceeds"].includes(proof.source) ||
      proof.provider !== (proof.source === "apple_financial_report" ? "app_store" : "play_store") ||
      proof.provider !== period.provider || proof.productId !== period.productId || proof.purchaseReference !== period.purchaseReference ||
      !["reconciled", "refunded", "disputed"].includes(proof.status) || !integer(proof.netEurMicros) || proof.netEurMicros > period.grossEurMicros ||
      !integer(proof.observedAtMillis) || proof.observedAtMillis <= 0 || proof.observedAtMillis > now ||
      typeof proof.evidenceId !== "string" || !/^[a-zA-Z0-9_.:-]{1,160}$/.test(proof.evidenceId)) return null;
  return {schemaVersion: 1, currency: "EUR", source: proof.source, provider: proof.provider, productId: proof.productId,
    purchaseReference: proof.purchaseReference, status: proof.status, netEurMicros: proof.netEurMicros,
    observedAtMillis: proof.observedAtMillis, evidenceId: proof.evidenceId};
}
function evaluateFundedReservation({funding, claim, uid, context, amount, now, appleSourceApproved = false}) {
  const uidHash = hash(uid), receipt = receiptKey(context.period);
  if (!funding || !claim) return fail("paid_funding_missing");
  const pooled = claim.source === "apple_aggregate_allocation";
  if (pooled && appleSourceApproved !== true) return fail("paid_funding_source_unverified");
  const net = pooled ? funding.allocatedNetEurMicros : funding.netEurMicros;
  if (funding.status !== "available" || claim.status !== "confirmed") return fail("paid_funding_frozen");
  if (funding.schemaVersion !== 1 || funding.currency !== "EUR" || claim.schemaVersion !== 1 || claim.currency !== "EUR" ||
      funding.uidHash !== uidHash || claim.uidHash !== uidHash || funding.termId !== context.termID || claim.termId !== context.termID ||
      funding.receiptKey !== receipt || funding.proofHash !== claim.proofHash ||
      !/^[a-f0-9]{64}$/.test(funding.proofHash || "") ||
      !(context.period.provider === "app_store" ? ["apple_financial_report", "apple_aggregate_allocation"] : ["google_reconciled_proceeds"]).includes(claim.source) ||
      (!pooled && funding.appleAllocation != null) ||
      !integer(funding.creditedEurMicros) || funding.creditedEurMicros <= 0 || funding.creditedEurMicros > context.terms.termBudgetEurMicros ||
      !integer(funding.reservedEurMicros) || !integer(net) ||
      !integer(funding.operatingReserveEurMicros) || !integer(funding.refundReserveEurMicros) ||
      !Number.isSafeInteger(funding.creditedEurMicros + funding.operatingReserveEurMicros + funding.refundReserveEurMicros) ||
      funding.creditedEurMicros + funding.operatingReserveEurMicros + funding.refundReserveEurMicros > net ||
      !integer(funding.verifiedAtMillis) || funding.verifiedAtMillis <= 0 || funding.verifiedAtMillis > now ||
      !integer(amount) || amount <= 0) return fail("paid_funding_invalid");
  const next = funding.reservedEurMicros + amount;
  if (!Number.isSafeInteger(next) || next > funding.creditedEurMicros) return fail("paid_funding_exhausted");
  return {allowed: true, next: {...funding, reservedEurMicros: next}, remainingEurMicros: funding.creditedEurMicros - next};
}
module.exports = {normalizeFundingProof, evaluateFundedReservation, receiptKey};
