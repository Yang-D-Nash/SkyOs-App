"use strict";
const {moneyMicros, providerTime, hash} = require("./store-net-values");
const {googlePaidPeriod} = require("./paid-ai-store-receipt");
const {tokenHash, PACKAGE} = require("./google-play-contract");
const {isDeepStrictEqual} = require("node:util");
function normalizeGoogleNetProceeds({order, state, period, tokenID, now}) {
  if (state.environment !== "production" || order?.orderId !== period.purchaseReference || state.productId !== period.productId ||
      typeof order.purchaseToken !== "string" || tokenHash(PACKAGE, order.purchaseToken) !== tokenID ||
      !Array.isArray(order.lineItems) || order.lineItems.length !== 1 || order.lineItems[0]?.productId !== period.productId)
    throw Error("net_order_binding_invalid");
  const at = providerTime(order.lastEventTime, now);
  if (["REFUNDED", "PARTIALLY_REFUNDED", "PENDING_REFUND", "CANCELED"].includes(order.state) ||
      order.orderHistory?.refundEvent || order.orderHistory?.cancellationEvent || order.orderHistory?.partialRefundEvents?.length)
    return {action: "freeze", period, reason: "google_order_refund_or_cancellation", observedAtMillis: at};
  if (order.state !== "PROCESSED" || state.status !== "active")
    return {action: "freeze", period, reason: "google_order_or_subscription_not_active", observedAtMillis: at};
  if (at < period.startEpochSeconds * 1000) throw Error("net_time_unverified");
  const verifiedPeriod = googlePaidPeriod({order, state, tokenID});
  if (!isDeepStrictEqual(verifiedPeriod, period)) throw Error("net_funded_period_changed");
  const net = moneyMicros(order.developerRevenueInBuyerCurrency);
  if (net <= 0 || net > period.grossEurMicros) throw Error("net_proceeds_unverified");
  return {action: "record", period: verifiedPeriod, evidenceLevel: "provider_net_not_bank_payout", proof: {
    schemaVersion: 1, currency: "EUR", source: "google_reconciled_proceeds", provider: "play_store",
    productId: period.productId, purchaseReference: period.purchaseReference, status: "reconciled", netEurMicros: net,
    observedAtMillis: at, evidenceId: `google-net:${hash(`${PACKAGE}:${order.orderId}`)}`,
  }};
}
module.exports = {normalizeGoogleNetProceeds};
