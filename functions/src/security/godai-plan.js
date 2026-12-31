"use strict";
const {hash} = require("./paid-ai-period");

const positive = value => Number.isSafeInteger(value) && value > 0;
const reference = value => typeof value === "string" && value.length <= 255 && /^\S+$/.test(value);
const digest = value => typeof value === "string" && /^[a-f0-9]{64}$/.test(value);

// Only the raw server-owned users/{uid}/entitlements/ai snapshot for this admission.
// The native stores and Stripe reconciler bind the verified purchase to the account.
// This selects a model tier, never a budget, refund, or provider spending permission.
function godaiPlan(entitlement, nowMillis) {
  if (!positive(nowMillis) || entitlement?.schemaVersion !== 2 || !positive(entitlement.version) ||
      entitlement.status !== "active" || entitlement.environment !== "production" ||
      !["creator", "studio"].includes(entitlement.plan) || !reference(entitlement.productId) ||
      !reference(entitlement.purchaseReference) || !reference(entitlement.originEventId)) return "free";

  const {provider, source, originEventId, periodStartEpochSeconds: start, periodEndEpochSeconds: end} = entitlement;
  const nowSeconds = Math.floor(nowMillis / 1000);
  if (!positive(end) || end > 253402300799 || end <= nowSeconds) return "free";
  // Play subscriptionsv2 supplies expiry; the projection omits a missing term start.
  if (!(provider === "play_store" && start === undefined) && (!positive(start) || start > nowSeconds)) return "free";

  switch (provider) {
    case "app_store":
      return source === "ios" && /^apple_native_[a-f0-9]{64}$/.test(originEventId) &&
        entitlement.appleStatusCode === 1 && entitlement.applePaidPeriodEndEpochSeconds === end &&
        reference(entitlement.originalTransactionId) && digest(entitlement.appleCurrentProofHash) ? "pro" : "free";
    case "play_store":
      return source === "android" && /^play_(native|rtdn)_[a-f0-9]{64}$/.test(originEventId) &&
        digest(entitlement.playPurchaseTokenHash) ? "pro" : "free";
    case "stripe":
      return source === "stripe_webhook" && /^sub_[A-Za-z0-9_]+$/.test(entitlement.purchaseReference) &&
        typeof entitlement.stripeEventId === "string" && /^evt_[A-Za-z0-9_]{1,250}$/.test(entitlement.stripeEventId) &&
        positive(entitlement.stripeEventCreatedAtSeconds) && originEventId === "stripe_" + hash(entitlement.stripeEventId) ?
        "pro" : "free";
    default:
      return "free";
  }
}

module.exports = {godaiPlan};
