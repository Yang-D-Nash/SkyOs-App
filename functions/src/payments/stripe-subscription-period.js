"use strict";
const {stripeCheckoutSubscriptionStatus} = require("./stripe-subscription-state");
// Verified snapshot payloads only. Pure shape validation; never retrieves or expands provider data.
const owns = (value, key) => Object.prototype.hasOwnProperty.call(value || {}, key);
const text = value => typeof value === "string" ? value.trim() : "";
const reference = value => text(value) || text(value?.id);
const positive = value => Number.isSafeInteger(value) && value > 0 && value <= 253402300799;
const invalid = reason => ({ok: false, reason});
const pair = (start, end) => positive(start) && positive(end) && end > start;
function apiContract(value) {
  if (value === undefined || value === null) return {ok: true, version: null, itemPeriodsRequired: false};
  if (typeof value !== "string" || !/^\d{4}-\d{2}-\d{2}(?:\.[a-z][a-z0-9_-]{0,39})?$/.test(value) ||
      !Number.isFinite(Date.parse(value.slice(0, 10))) || new Date(value.slice(0, 10)).toISOString().slice(0, 10) !== value.slice(0, 10))
    return invalid("stripe_api_version_invalid");
  return {ok: true, version: value, itemPeriodsRequired: value.slice(0, 10) >= "2025-03-31"};
}
function resolveStripeSubscriptionPeriod(subscription, apiVersion) {
  const api = apiContract(apiVersion);
  if (!api.ok) return api;
  if (subscription?.object !== "subscription" || !reference(subscription)) return invalid("stripe_subscription_snapshot_required");
  const list = subscription.items;
  if (!list || !Array.isArray(list.data) || list.data.length !== 1 ||
      (owns(list, "has_more") && list.has_more !== false) || (owns(list, "total_count") && list.total_count !== 1))
    return invalid("stripe_subscription_items_ambiguous");
  const item = list.data[0], priceID = reference(item?.price);
  if (!item || !priceID || (owns(item, "quantity") && item.quantity !== 1)) return invalid("stripe_subscription_item_invalid");
  if (owns(item, "subscription") && reference(item.subscription) !== reference(subscription)) return invalid("stripe_item_subscription_conflict");
  if (text(subscription.metadata?.priceId) && text(subscription.metadata.priceId) !== priceID) return invalid("stripe_price_conflict");
  const hasItemPeriod = owns(item, "current_period_start") || owns(item, "current_period_end");
  const hasLegacyPeriod = owns(subscription, "current_period_start") || owns(subscription, "current_period_end");
  if (hasItemPeriod && !pair(item.current_period_start, item.current_period_end)) return invalid("stripe_item_period_invalid");
  if (hasLegacyPeriod && !pair(subscription.current_period_start, subscription.current_period_end)) return invalid("stripe_legacy_period_invalid");
  if (!hasItemPeriod && api.itemPeriodsRequired) return invalid("stripe_item_period_missing");
  if (!hasItemPeriod && !hasLegacyPeriod) return invalid("stripe_period_missing");
  if (hasItemPeriod && hasLegacyPeriod && (item.current_period_start !== subscription.current_period_start ||
      item.current_period_end !== subscription.current_period_end)) return invalid("stripe_period_conflict");
  const source = hasItemPeriod ? item : subscription;
  return {ok: true, priceID, start: source.current_period_start, end: source.current_period_end,
    source: hasItemPeriod ? "subscription_item" : "legacy_subscription", apiVersion: api.version};
}
function resolveStripeEventPeriod({event, object, previous = {}, fallbackPriceID = ""}) {
  const api = apiContract(event?.api_version);
  if (!api.ok) return api;
  if (object?.mode !== "subscription") {
    if (!text(event?.type).startsWith("customer.subscription.")) return invalid("stripe_subscription_snapshot_required");
    return resolveStripeSubscriptionPeriod(object, event?.api_version);
  }
  if (!text(event?.type).startsWith("checkout.session.")) return invalid("stripe_checkout_snapshot_invalid");
  const paidCheckout = stripeCheckoutSubscriptionStatus(event.type, object) === "active";
  if (paidCheckout && !reference(object.subscription)) return invalid("stripe_subscription_reference_missing");
  const priceID = text(object.metadata?.priceId) || text(fallbackPriceID);
  if (object.subscription && typeof object.subscription === "object") {
    const period = resolveStripeSubscriptionPeriod(object.subscription, event?.api_version);
    if (!period.ok) return period;
    if (priceID && period.priceID !== priceID) return invalid("stripe_price_conflict");
    if (paidCheckout && !["active", "trialing"].includes(object.subscription.status)) return invalid("stripe_checkout_subscription_status_conflict");
    if (owns(object.subscription, "customer") && reference(object.subscription.customer) !== reference(object.customer))
      return invalid("stripe_checkout_customer_conflict");
    return period;
  }
  // A Checkout Session carries no subscription billing period. Never use expires_at, created or invoice guesses.
  const samePurchase = reference(object.subscription) && previous.provider === "stripe" && previous.purchaseReference === reference(object.subscription) &&
    previous.productId === priceID && pair(previous.periodStartEpochSeconds, previous.periodEndEpochSeconds);
  return {ok: true, priceID, start: samePurchase ? previous.periodStartEpochSeconds : 0,
    end: samePurchase ? previous.periodEndEpochSeconds : 0,
    source: samePurchase ? "same_subscription_snapshot" : "checkout_unavailable", apiVersion: api.version};
}
module.exports = {resolveStripeSubscriptionPeriod, resolveStripeEventPeriod};
