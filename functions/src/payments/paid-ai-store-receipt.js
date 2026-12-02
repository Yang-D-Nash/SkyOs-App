"use strict";
const {normalizePaidPeriod} = require("../security/paid-ai-period");
const {tokenHash, PACKAGE} = require("./google-play-contract");
const {PlayReviewError} = require("./google-play-state");
const seconds = value => {
  const millis = typeof value === "string" ? Date.parse(value) : value;
  return Number.isSafeInteger(millis) && millis > 0 ? Math.floor(millis / 1000) : 0;
};
function applePaidPeriod(transaction) {
  const p = transaction?.payload;
  if (!p || transaction.environment?.toLowerCase() !== "production" || p.revocationDate || p.isUpgraded === true ||
      p.offerType != null || p.currency !== "EUR" || !Number.isSafeInteger(p.price) || p.price <= 0) return null;
  return normalizePaidPeriod({schemaVersion: 1, source: "apple_signed_transaction", provider: "app_store", productId: p.productId,
    purchaseReference: p.transactionId, startEpochSeconds: seconds(p.purchaseDate), endEpochSeconds: seconds(p.expiresDate),
    currency: "EUR", grossEurMicros: p.price * 1000});
}
function euroMicros(money) {
  if (money?.currencyCode !== "EUR" || typeof money.units !== "string" || !/^(0|[1-9][0-9]{0,12})$/.test(money.units) ||
      !Number.isInteger(money.nanos ?? 0) || (money.nanos ?? 0) < 0 || (money.nanos ?? 0) >= 1e9) return 0;
  const n = BigInt(money.units) * 1000000n + BigInt(Math.floor((money.nanos || 0) / 1000));
  return n > 0 && n <= BigInt(Number.MAX_SAFE_INTEGER) ? Number(n) : 0;
}
function googlePaidPeriod({order, state, tokenID}) {
  const lines = order?.lineItems;
  const line = Array.isArray(lines) && lines.length === 1 ? lines[0] : null;
  const details = line?.subscriptionDetails;
  if (state.environment !== "production" || state.status !== "active" || order?.state !== "PROCESSED" ||
      order.orderId !== state.purchaseReference || typeof order.purchaseToken !== "string" ||
      tokenHash(PACKAGE, order.purchaseToken) !== tokenID || line?.productId !== state.productId ||
      !details?.offerPhaseDetails?.baseDetails || Object.keys(details.offerPhaseDetails).length !== 1)
    throw new PlayReviewError("paid_order_unverified");
  const period = normalizePaidPeriod({schemaVersion: 1, source: "google_order", provider: "play_store", productId: state.productId,
    purchaseReference: state.purchaseReference, startEpochSeconds: seconds(details.servicePeriodStartTime),
    endEpochSeconds: seconds(details.servicePeriodEndTime), currency: "EUR", grossEurMicros: euroMicros(order.total)});
  if (!period) throw new PlayReviewError("paid_order_period_unverified");
  return period;
}
async function prepareGooglePaidPeriod({db, fetchOrder, state, tokenID, paidPolicyEnabled = false}) {
  // No extra provider request unless the explicitly enabled schema-2 cost policy requires it.
  if (paidPolicyEnabled !== true || !fetchOrder || state.status !== "active" || state.environment !== "production") return null;
  const policy = await db.doc("adminConfig/aiPaidPolicy").get();
  if (policy.data()?.enabled !== true || policy.data()?.schemaVersion !== 2) return null;
  if (!state.purchaseReference) throw new PlayReviewError("paid_order_reference_missing");
  const order = await fetchOrder({packageName: PACKAGE, orderId: state.purchaseReference});
  return googlePaidPeriod({order, state, tokenID});
}
module.exports = {applePaidPeriod, googlePaidPeriod, prepareGooglePaidPeriod};
