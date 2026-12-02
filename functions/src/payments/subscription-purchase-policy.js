"use strict";
const {nativeSubscriptionProductMap} = require("./native-subscription-catalog");
const closed = new Set(["inactive", "expired", "canceled", "cancelled", "revoked", "none", "free"]);
const providers = new Set(["app_store", "play_store", "stripe", "revenuecat"]);
const text = value => typeof value === "string" ? value.trim().toLowerCase() : "";

// Conservative admission only. Expiry alone is never proof of checkout cancellation.
function subscriptionPurchaseIssue({user = {}, entitlement = null, nowMs = Date.now()}) {
  for (const source of [
    {status: user.aiSubscriptionStatus, provider: user.aiSubscriptionProvider, end: user.aiSubscriptionCurrentPeriodEndEpochSeconds, canonical: false,
      hasReference: [user.aiSubscriptionStripeSubscriptionId, user.aiSubscriptionStripeCheckoutSessionId, user.aiSubscriptionOriginalTransactionId,
        user.aiSubscriptionTransactionId, user.aiSubscriptionCheckoutExpiresAtEpochSeconds].some(value => value != null && value !== "" && value !== 0)},
    ...(entitlement === null ? [] : [{status: entitlement.status, provider: entitlement.provider, end: entitlement.periodEndEpochSeconds, canonical: true}]),
  ]) {
    const status = text(source.status), provider = text(source.provider);
    if ((source.status != null && typeof source.status !== "string") || (source.provider != null && typeof source.provider !== "string")) return "unknown";
    if (provider && !providers.has(provider)) return "unknown";
    if (!status) { if (provider || source.canonical || source.hasReference || (source.end != null && source.end !== 0)) return "unknown"; continue; }
    if (status === "checkout_pending") return "checkout_pending";
    if (!closed.has(status)) return ["active", "trialing", "past_due", "unpaid", "pending", "paused", "incomplete"].includes(status) ? "existing_subscription" : "unknown";
    if (source.end != null && (typeof source.end !== "number" || !Number.isFinite(source.end) || source.end < 0 || source.end * 1000 > nowMs)) return "unknown";
  }
  return null;
}
function purchaseIssueMessage(issue) {
  return issue === "checkout_pending" ? "Ein Checkout ist noch nicht sicher abgeschlossen. Erst den ursprünglichen Zahlungsvorgang prüfen; keinen zweiten Kauf starten." :
    issue === "existing_subscription" ? "Für dieses App-Konto besteht bereits ein Abo oder Zahlungsvorgang – unabhängig vom Anbieter. Bitte im ursprünglichen Store verwalten oder Käufe wiederherstellen." :
      "Der Abo-Status ist nicht eindeutig bestätigt. Erst Kontostatus bzw. Support prüfen; kein zusätzlicher Kauf wird gestartet.";
}
function configuredPurchaseProduct(settings, provider, plan, period) {
  const s = settings?.aiSubscriptions || {};
  if (s.enabled !== true || !["creator", "studio"].includes(plan) || !["monthly", "yearly"].includes(period)) return null;
  if (provider === "stripe") {
    const creator = typeof s.creatorPriceId === "string" ? s.creatorPriceId.trim() : "";
    const studio = typeof s.studioPriceId === "string" ? s.studioPriceId.trim() : "";
    return period === "monthly" && settings.stripe?.connected === true && settings.stripe?.enabled === true &&
      creator && studio && creator !== studio ? (plan === "creator" ? creator : studio) : null;
  }
  const prefix = provider === "app_store" ? "ios" : provider === "play_store" ? "android" : null;
  if (!prefix) return null;
  const ids = ["Creator", "Studio"].flatMap(p => ["", "Yearly"].map(term => s[`${prefix}${p}${term}ProductId`])).filter(x => typeof x === "string" && x.trim()).map(x => x.trim());
  if (prefix === "ios" && (new Set(ids).size !== ids.length || !/^[0-9]+$/.test(String(s.iosAppAppleId)) || !Number.isSafeInteger(Number(s.iosAppAppleId)) || Number(s.iosAppAppleId) <= 0)) return null;
  if (prefix === "android" && ["", "Yearly"].some(term => s[`androidCreator${term}ProductId`] && s[`androidCreator${term}ProductId`] === s[`androidStudio${term}ProductId`])) return null;
  const cap = plan === "creator" ? "Creator" : "Studio";
  const key = `${prefix}${cap}${period === "yearly" ? "Yearly" : ""}ProductId`;
  const id = s[key];
  return typeof id === "string" && nativeSubscriptionProductMap(settings, prefix)[id.trim()] === plan ? id.trim() : null;
}
module.exports = {subscriptionPurchaseIssue, purchaseIssueMessage, configuredPurchaseProduct};
