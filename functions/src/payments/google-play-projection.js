"use strict";
function projectGoogleEntitlement({uid, user, previous = {}, state, tokenID, eventID, role, timestamp, deleteField,
  canonicalPayload, capabilities, limitsForPlan, limitsForRole, now, paidAiPeriod}) {
  const active = state.shouldGrantEntitlement, plan = active ? state.plan : null;
  const limits = active ? limitsForPlan(state.plan) : limitsForRole(role);
  const periodUnchanged = previous.productId === state.productId && previous.periodEndEpochSeconds === state.currentPeriodEndEpochSeconds;
  const entitlement = {...canonicalPayload({status: state.status, plan, provider: "play_store", source: "android",
    productId: state.productId, periodStartEpochSeconds: periodUnchanged ? previous.periodStartEpochSeconds || 0 : 0,
    periodEndEpochSeconds: state.currentPeriodEndEpochSeconds, environment: state.environment, purchaseReference: state.purchaseReference,
    capabilities: capabilities({plan, status: state.status, role}), updatedAtEpochMillis: now},
  {originEventId: eventID, version: (previous.version || 0) + 1}), playPurchaseTokenHash: tokenID,
  policyRevision: periodUnchanged && previous.policyRevision ? previous.policyRevision : deleteField()};
  entitlement.paidAiPeriod = active && paidAiPeriod ? paidAiPeriod : deleteField();
  const updates = {...limits, aiSubscriptionStatus: state.status, aiSubscriptionPlan: state.plan,
    aiSubscriptionProvider: "play_store", aiSubscriptionSourcePlatform: "android", aiSubscriptionProductId: state.productId,
    aiSubscriptionPlayTokenHash: tokenID, aiSubscriptionCurrentPeriodEndEpochSeconds: state.currentPeriodEndEpochSeconds,
    aiSubscriptionStoreEnvironment: state.environment, aiSubscriptionCancelAtPeriodEnd: state.cancelAtPeriodEnd,
    aiSubscriptionCheckoutExpiresAtEpochSeconds: deleteField(), aiSubscriptionPriceId: deleteField(),
    aiSubscriptionOriginalTransactionId: deleteField(), aiSubscriptionTransactionId: deleteField(), aiSubscriptionUpdatedAt: timestamp()};
  if (active && user.aiSubscriptionStatus !== "active") updates.aiSubscriptionActivatedAt = timestamp();
  return {updates, entitlement};
}
module.exports = {projectGoogleEntitlement};
