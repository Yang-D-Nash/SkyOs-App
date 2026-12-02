"use strict";
const {PACKAGE, hash, tokenHash} = require("./google-play-contract");
const {PlayReviewError} = require("./google-play-state");
const {subscriptionPurchaseIssue} = require("./subscription-purchase-policy");
function readRtdn(event, config) {
  const expected = `//pubsub.googleapis.com/projects/${config.projectID}/topics/${config.topic}`;
  if (event?.source !== expected || event?.type !== "google.cloud.pubsub.topic.v1.messagePublished") throw new PlayReviewError("rtdn_source_invalid");
  const message = event.data?.message, id = message?.messageId;
  if (typeof id !== "string" || !/^[A-Za-z0-9_-]{1,200}$/.test(id)) throw new PlayReviewError("rtdn_message_invalid");
  const raw = message.data;
  if (typeof raw !== "string" || raw.length > 32768 || !/^[A-Za-z0-9+/]*={0,2}$/.test(raw)) throw new PlayReviewError("rtdn_payload_invalid");
  let value; try { value = JSON.parse(Buffer.from(raw, "base64").toString("utf8")); } catch { throw new PlayReviewError("rtdn_payload_invalid"); }
  if (value?.packageName !== PACKAGE || value.version !== "1.0") throw new PlayReviewError("rtdn_package_invalid");
  const fields = ["subscriptionNotification", "testNotification", "oneTimeProductNotification", "voidedPurchaseNotification", "pendingRefundReviewNotification"].filter(key => value[key] != null);
  if (fields.length !== 1) throw new PlayReviewError("rtdn_kind_invalid");
  if (fields[0] !== "subscriptionNotification") return {ignored: true, reason: fields[0] === "testNotification" ? "test" : "not_subscription"};
  const n = value.subscriptionNotification, type = n?.notificationType, token = n?.purchaseToken;
  if (n.version !== "1.0" || !Number.isInteger(type) || ![1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 19, 20, 22].includes(type) ||
      typeof token !== "string" || !token || token.length > 4096 || /[\s\x00-\x1f]/.test(token)) throw new PlayReviewError("rtdn_notification_invalid");
  const at = Number(value.eventTimeMillis);
  if (!Number.isSafeInteger(at) || at <= 0) throw new PlayReviewError("rtdn_time_invalid");
  return {eventID: hash(`${expected}:${id}`), tokenID: tokenHash(PACKAGE, token), token, notificationType: type, eventTimeMillis: at, packageName: PACKAGE};
}
function billingFingerprint(user = {}, entitlement = {}) {
  return JSON.stringify([user.aiSubscriptionProvider, user.aiSubscriptionStatus, user.aiSubscriptionProductId, user.aiSubscriptionCurrentPeriodEndEpochSeconds,
    user.aiSubscriptionPlayTokenHash, entitlement.provider, entitlement.status, entitlement.productId, entitlement.periodEndEpochSeconds,
    entitlement.playPurchaseTokenHash, entitlement.originEventId, entitlement.updatedAtEpochMillis, user.quotaPlan, user.aiAccessEnabled,
    user.aiTextRequestsPerDay, user.aiVisualRequestsPerDay, user.aiAgentRequestsPerDay, user.aiHistoryRetentionDays,
    user.aiSubscriptionPlan, entitlement.paidAiPeriod]);
}
function sameVerifiedFinancialState(user, canonical, state, tokenID) {
  return user.aiSubscriptionProvider === "play_store" && canonical.provider === "play_store" &&
    user.aiSubscriptionStatus === state.status && canonical.status === state.status &&
    user.aiSubscriptionPlan === state.plan && user.aiSubscriptionCancelAtPeriodEnd === state.cancelAtPeriodEnd && canonical.purchaseReference === state.purchaseReference &&
    user.aiSubscriptionPlayTokenHash === tokenID && canonical.playPurchaseTokenHash === tokenID &&
    user.aiSubscriptionProductId === state.productId && canonical.productId === state.productId &&
    user.aiSubscriptionCurrentPeriodEndEpochSeconds === state.currentPeriodEndEpochSeconds && canonical.periodEndEpochSeconds === state.currentPeriodEndEpochSeconds &&
    (canonical.plan || null) === (state.shouldGrantEntitlement ? state.plan : null) && canonical.environment === state.environment;
}
function assertPlayReconciliation({uid, user, entitlement, state, tokenID, linkedTokenID, gate, now}) {
  if (!uid || !user) throw new PlayReviewError("account_missing");
  if (!user.aiSubscriptionProvider && [user.aiSubscriptionStripeSubscriptionId, user.aiSubscriptionStripeCheckoutSessionId,
    user.aiSubscriptionOriginalTransactionId, user.aiSubscriptionTransactionId].some(v => v != null && v !== "")) throw new PlayReviewError("billing_reference_unresolved");
  const closed = ["", "inactive", "expired", "canceled", "cancelled", "revoked", "free", "none"];
  const handover = gate?.status === "reserved" && gate.provider === "play_store" && gate.productID === state.productId &&
    !subscriptionPurchaseIssue({user, entitlement: entitlement && Object.keys(entitlement).length ? entitlement : null, nowMs: now});
  for (const [provider, status] of [[user.aiSubscriptionProvider, user.aiSubscriptionStatus], [entitlement?.provider, entitlement?.status]]) {
    if (provider && provider !== "play_store" && !handover) throw new PlayReviewError("provider_conflict");
    if ((provider && !status) || (!provider && ["active", "pending", "paused", "past_due"].includes(status))) throw new PlayReviewError("billing_state_unknown");
    if (status != null && ![...closed, "active", "pending", "paused", "past_due"].includes(status)) throw new PlayReviewError("billing_state_unknown");
  }
  if (gate && gate.status === "reserved" && (gate.provider !== "play_store" || gate.productID !== state.productId)) throw new PlayReviewError("admission_conflict");
  const previousToken = entitlement?.playPurchaseTokenHash || user.aiSubscriptionPlayTokenHash;
  if (previousToken && previousToken !== tokenID && linkedTokenID !== previousToken) throw new PlayReviewError("purchase_token_conflict");
  if (!previousToken && [user.aiSubscriptionStatus, entitlement?.status].includes("active")) throw new PlayReviewError("legacy_token_binding_missing");
  if (state.status !== "active" && (!previousToken || previousToken !== tokenID)) throw new PlayReviewError("inactive_purchase_unbound");
  if (state.shouldGrantEntitlement && entitlement?.provider === "play_store" &&
    Number(entitlement.periodEndEpochSeconds) * 1000 > now && state.currentPeriodEndEpochSeconds < entitlement.periodEndEpochSeconds) throw new PlayReviewError("period_would_regress");
}
module.exports = {readRtdn, billingFingerprint, assertPlayReconciliation, sameVerifiedFinancialState};
