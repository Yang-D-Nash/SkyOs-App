"use strict";

const MONTHLY_LIMIT_EUR_MICROS = 15_000_000;
const WARNING_EUR_MICROS = 10_000_000;

function evaluateOwnerAiBudget({usedEurMicros, estimatedCostMicros, estimateCurrency, weight = 1}) {
  if (estimateCurrency !== "EUR") return {allowed: false, reason: "owner_budget_currency_unverified"};
  if (![usedEurMicros, estimatedCostMicros, weight].every(Number.isSafeInteger) ||
      usedEurMicros < 0 || estimatedCostMicros <= 0 || weight <= 0) {
    return {allowed: false, reason: "owner_budget_invalid_estimate"};
  }
  const reservation = estimatedCostMicros * weight;
  const nextEurMicros = usedEurMicros + reservation;
  if (!Number.isSafeInteger(nextEurMicros) || nextEurMicros > MONTHLY_LIMIT_EUR_MICROS) {
    return {allowed: false, reason: "owner_monthly_budget_reached"};
  }
  return {allowed: true, nextEurMicros,
    warning: nextEurMicros >= WARNING_EUR_MICROS,
    remainingEurMicros: MONTHLY_LIMIT_EUR_MICROS - nextEurMicros};
}

async function readOwnerAiBudget(transaction, reference, monthKey, estimate) {
  const snapshot = await transaction.get(reference);
  const data = snapshot.exists ? snapshot.data() : null;
  if (data && (data.currency !== "EUR" || data.monthKey !== monthKey)) {
    return {allowed: false, reason: "owner_budget_invalid_ledger"};
  }
  return evaluateOwnerAiBudget({...estimate, usedEurMicros: data ? data.reservedEurMicros : 0});
}

function ownerAiBudgetLedger(monthKey, decision) {
  if (!decision.allowed) throw new Error("Cannot persist a denied budget reservation");
  return {monthKey, currency: "EUR", reservedEurMicros: decision.nextEurMicros,
    limitEurMicros: MONTHLY_LIMIT_EUR_MICROS, warningEurMicros: WARNING_EUR_MICROS};
}

module.exports = {evaluateOwnerAiBudget, readOwnerAiBudget, ownerAiBudgetLedger,
  MONTHLY_LIMIT_EUR_MICROS, WARNING_EUR_MICROS};
