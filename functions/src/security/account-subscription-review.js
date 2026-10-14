"use strict";

const {HttpsError} = require("firebase-functions/v2/https");

// Local records are not authoritative proof that provider billing has ended.
function assertSubscriptionDeletionReviewed(user = {}, entitlement = {}, now = Date.now()) {
  const closed = new Set(["inactive", "expired", "canceled", "cancelled", "revoked"]);
  const statuses = [user.aiSubscriptionStatus, entitlement.status];
  const pendingStatus = statuses.some((value) => value !== undefined && value !== null && value !== "" &&
    (typeof value !== "string" || !closed.has(value.trim().toLowerCase())));
  const references = [user.aiSubscriptionStripeSubscriptionId, user.aiSubscriptionStripeCheckoutSessionId,
    user.aiSubscriptionOriginalTransactionId, user.aiSubscriptionTransactionId,
    entitlement.originalTransactionId, entitlement.purchaseReference];
  const hasReference = references.some((value) => value !== undefined && value !== null && value !== "");
  const periods = [user.aiSubscriptionCurrentPeriodEndEpochSeconds,
    user.aiSubscriptionCheckoutExpiresAtEpochSeconds, entitlement.periodEndEpochSeconds];
  const futureOrMalformedPeriod = periods.some((value) => value !== undefined && value !== null && value !== 0 &&
    (typeof value !== "number" || !Number.isFinite(value) || value < 0 || value * 1000 > now));
  if (pendingStatus || hasReference || futureOrMalformedPeriod) {
    throw new HttpsError("failed-precondition",
        "Vor der Kontoloeschung muessen Abo- und Zahlungsreferenzen geprueft werden. Die Kontoloeschung kuendigt kein Abo. Bitte kontaktiere den Support.",
        {reason: "account_deletion_requires_subscription_review"});
  }
}

module.exports = {assertSubscriptionDeletionReviewed};
