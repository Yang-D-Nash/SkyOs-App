"use strict";
const {subscriptionPurchaseIssue} = require("./subscription-purchase-policy");
const {assertAppleCurrentProof} = require("./apple-current-proof");
const {isDeepStrictEqual} = require("node:util");

function assertAppleReconciliation({uid, user, previous, gate, state, now, fail}) {
  const proof = assertAppleCurrentProof(state, now, fail, uid);
  if (!state || state.provider !== "app_store" || !["active", "expired", "canceled", "past_due"].includes(state.status) ||
      !["creator", "studio"].includes(state.plan) || !state.productId || !state.transactionId || !state.originalTransactionId ||
      !["Production", "Sandbox"].includes(state.environment) || !Number.isSafeInteger(state.signedAtEpochMillis) ||
      state.signedAtEpochMillis <= 0 || state.signedAtEpochMillis > now + 300000 ||
      !Number.isSafeInteger(state.currentPeriodEndEpochSeconds) || state.currentPeriodEndEpochSeconds <= 0)
    fail("apple_receipt_incomplete");
  if (state.status === "active" && (state.currentPeriodEndEpochSeconds * 1000 <= now ||
      !Number.isSafeInteger(state.currentPeriodStartEpochSeconds) || state.currentPeriodStartEpochSeconds <= 0 ||
      state.currentPeriodStartEpochSeconds * 1000 > now || state.currentPeriodStartEpochSeconds >= state.currentPeriodEndEpochSeconds))
    fail("apple_period_unverified");
  const foreign = [user.aiSubscriptionProvider, previous.provider].some(provider => provider && provider !== "app_store");
  const matchingGate = gate?.status === "reserved" && gate.provider === "app_store" && gate.productID === state.productId;
  if (foreign && (!matchingGate || subscriptionPurchaseIssue({user, entitlement: Object.keys(previous).length ? previous : null, nowMs: now})))
    fail("provider_conflict");
  if (gate?.status === "reserved" && !matchingGate) fail("admission_conflict");
  for (const [provider, status] of [[user.aiSubscriptionProvider, user.aiSubscriptionStatus], [previous.provider, previous.status]]) {
    if ((!provider && status && !["inactive", "expired", "free", "none"].includes(status)) ||
        (provider === "app_store" && !["active", "expired", "canceled", "inactive", "revoked", "past_due"].includes(status))) fail("billing_state_unknown");
  }
  if (!user.aiSubscriptionProvider && [user.aiSubscriptionStripeCheckoutSessionId, user.aiSubscriptionStripeSubscriptionId,
    user.aiSubscriptionPlayTokenHash].some(value => value != null && value !== "")) fail("billing_reference_unresolved");
  if (previous.provider === "app_store") {
    if (previous.environment && previous.environment !== state.environment) fail("apple_environment_conflict");
    if (previous.originalTransactionId && previous.originalTransactionId !== state.originalTransactionId &&
        Number(previous.periodEndEpochSeconds) * 1000 > now) fail("apple_purchase_lineage_conflict");
    const graceEnded = previous.appleStatusCode === 4 && [2, 3, 5].includes(proof.statusCode);
    if ((!graceEnded && state.currentPeriodEndEpochSeconds < Number(previous.periodEndEpochSeconds || 0)) ||
        state.signedAtEpochMillis < Number(previous.appleSignedAtEpochMillis || 0)) fail("apple_receipt_stale");
    const newerSignedRevocation = proof.statusCode === 5 && previous.purchaseReference === state.transactionId &&
      state.signedAtEpochMillis > Number(previous.appleSignedAtEpochMillis || 0);
    if ((!newerSignedRevocation && proof.requestedAt < Number(previous.appleStatusRequestStartedAtEpochMillis || 0)) ||
        proof.renewalSignedAt < Number(previous.appleRenewalSignedAtEpochMillis || 0)) fail("apple_current_status_stale");
    if (proof.requestedAt === previous.appleStatusRequestStartedAtEpochMillis && proof.statusCode !== previous.appleStatusCode &&
        proof.renewalSignedAt <= Number(previous.appleRenewalSignedAtEpochMillis || 0) &&
        state.signedAtEpochMillis <= Number(previous.appleSignedAtEpochMillis || 0)) fail("apple_current_status_order_ambiguous");
    if (previous.status === "canceled" && state.status === "active" && previous.purchaseReference === state.transactionId &&
        state.signedAtEpochMillis <= Number(previous.appleSignedAtEpochMillis || 0)) fail("apple_receipt_stale");
  }
}

function sameAppleFinancialState(user, previous, state) {
  return user.aiSubscriptionProvider === "app_store" && previous.provider === "app_store" &&
    user.aiSubscriptionStatus === state.status && previous.status === state.status &&
    user.aiSubscriptionPlan === state.plan && (previous.plan || null) === (state.status === "active" ? state.plan : null) &&
    user.aiSubscriptionProductId === state.productId && previous.productId === state.productId &&
    user.aiSubscriptionTransactionId === state.transactionId && previous.purchaseReference === state.transactionId &&
    user.aiSubscriptionOriginalTransactionId === state.originalTransactionId && user.aiSubscriptionStoreEnvironment === state.environment &&
    previous.originalTransactionId === state.originalTransactionId && previous.environment === state.environment &&
    user.aiSubscriptionCurrentPeriodEndEpochSeconds === state.currentPeriodEndEpochSeconds &&
    previous.periodEndEpochSeconds === state.currentPeriodEndEpochSeconds &&
    (user.aiSubscriptionCancelAtPeriodEnd === true) === (state.cancelAtPeriodEnd === true);
}

function sameAppleProof(previous, state) {
  return previous.appleSignedAtEpochMillis === state.signedAtEpochMillis &&
    previous.appleStatusCode === state.currentStatusProof.statusCode &&
    previous.appleRenewalSignedAtEpochMillis === state.currentStatusProof.renewalSignedAt &&
    previous.appleCurrentProofHash === state.currentStatusProof.stateHash &&
    isDeepStrictEqual(previous.paidAiPeriod || null, state.status === "active" ? state.paidAiPeriod || null : null);
}
module.exports = {assertAppleReconciliation, sameAppleFinancialState, sameAppleProof};
