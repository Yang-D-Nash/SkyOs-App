"use strict";
class PlayReviewError extends Error {
  constructor(reason) { super(reason); this.reason = reason; }
}
const text = value => typeof value === "string" ? value.trim() : "";
function expiry(value) {
  const parsed = typeof value === "string" ? Date.parse(value) : NaN;
  return Number.isFinite(parsed) && parsed > 0 ? Math.floor(parsed / 1000) : 0;
}
function resolveGooglePlaySubscriptionState({purchase = {}, requestedProductId = "", productIdToPlan = {}, nowEpochSeconds = Math.floor(Date.now() / 1000), errorFactory = reason => new PlayReviewError(reason)}) {
  const review = reason => { throw errorFactory(reason); };
  const states = {SUBSCRIPTION_STATE_ACTIVE: "active", SUBSCRIPTION_STATE_IN_GRACE_PERIOD: "active", SUBSCRIPTION_STATE_PENDING: "pending",
    SUBSCRIPTION_STATE_ON_HOLD: "past_due", SUBSCRIPTION_STATE_PAUSED: "paused", SUBSCRIPTION_STATE_CANCELED: "canceled",
    SUBSCRIPTION_STATE_EXPIRED: "inactive", SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED: "canceled"};
  const rawState = text(purchase.subscriptionState);
  if (!Object.hasOwn(states, rawState)) review("play_state_unknown");
  const items = Array.isArray(purchase.lineItems) ? purchase.lineItems : [];
  // Do not silently pick a different SKU or ignore an unrecognized paid line item.
  if (items.length !== 1) review("play_items_ambiguous");
  const item = items[0], productId = text(item?.productId), plan = productIdToPlan[productId];
  if (!["creator", "studio"].includes(plan) || (requestedProductId && productId !== requestedProductId)) review("play_product_unmapped");
  const end = expiry(item.expiryTime), future = end > nowEpochSeconds;
  const pending = rawState === "SUBSCRIPTION_STATE_PENDING" || rawState === "SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED";
  if (!pending && !end) review("play_period_unverified");
  let status = states[rawState];
  if (rawState === "SUBSCRIPTION_STATE_CANCELED" && future) status = "active";
  if (status === "active" && !future) review("play_active_period_invalid");
  if (rawState === "SUBSCRIPTION_STATE_EXPIRED" && future) review("play_expired_period_invalid");
  const acknowledgementState = text(purchase.acknowledgementState);
  if (!["ACKNOWLEDGEMENT_STATE_PENDING", "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED"].includes(acknowledgementState)) review("play_ack_state_unknown");
  return {status, plan, productId, provider: "play_store", sourcePlatform: "android", rawState, acknowledgementState,
    currentPeriodEndEpochSeconds: end, purchaseReference: text(item.latestSuccessfulOrderId) || text(purchase.latestOrderId),
    environment: purchase.testPurchase ? "test" : "production", linkedPurchaseToken: text(purchase.linkedPurchaseToken),
    cancelAtPeriodEnd: rawState === "SUBSCRIPTION_STATE_CANCELED" && future, shouldGrantEntitlement: status === "active",
    needsAcknowledgement: status === "active" && acknowledgementState === "ACKNOWLEDGEMENT_STATE_PENDING"};
}
module.exports = {resolveGooglePlaySubscriptionState, PlayReviewError};
