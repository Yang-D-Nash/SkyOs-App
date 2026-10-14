"use strict";

const crypto = require("crypto");
const admin = require("firebase-admin");
const {recordAccountWriteLifecycle} = require("../security/account-commerce-lifecycle");

function reference(value) {
  if (typeof value === "string") return value.slice(0, 255);
  return value && typeof value.id === "string" ? value.id.slice(0, 255) : null;
}

/** Caller must first verify the Stripe signature. Never call for an unverified payload. */
async function applySubscriptionUpdateOrReview({uid, expectedUid, updates, event, object}) {
  if (typeof event?.id !== "string" || !/^evt_[A-Za-z0-9_]{1,250}$/.test(event.id)) {
    throw new Error("Verified subscription event has no valid Stripe event ID");
  }
  const firestore = admin.firestore();
  const reviewId = crypto.createHash("sha256").update(event.id).digest("hex");
  const reviewRef = firestore.collection("aiSubscriptionReview").doc(reviewId);
  return firestore.runTransaction(async (transaction) => {
    const priorReview = await transaction.get(reviewRef);
    if (priorReview.exists) return {applied: false, reviewRequired: true};
    const barrierRef = uid ? firestore.collection("accountCommerceLifecycle").doc(uid) : null;
    const userRef = uid ? firestore.collection("users").doc(uid) : null;
    const barrier = barrierRef ? await transaction.get(barrierRef) : null;
    const user = userRef ? await transaction.get(userRef) : null;
    let reason = !uid || !user?.exists ? "account_missing" : null;
    if (barrier?.exists && barrier.data().status !== "active") reason = "account_lifecycle_blocked";
    if (expectedUid && uid && expectedUid !== uid) reason = "account_mapping_conflict";
    if (reason) {
      // Keep provider references for manual reconciliation, not arbitrary customer payloads.
      transaction.create(reviewRef, {
        provider: "stripe", providerEventId: event.id,
        eventType: String(event.type || "").slice(0, 160),
        providerCreatedAtSeconds: Number.isSafeInteger(event.created) ? event.created : null,
        livemode: event.livemode === true,
        resolvedUid: uid || null, expectedUid: expectedUid || null,
        reason, status: "review_required",
        objectId: reference(object), customerId: reference(object.customer),
        subscriptionId: reference(object.subscription) ||
          (String(object.object || "") === "subscription" ? reference(object) : null),
        providerStatus: typeof object.status === "string" ? object.status.slice(0, 80) : null,
        paymentStatus: typeof object.payment_status === "string" ? object.payment_status.slice(0, 80) : null,
        receivedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      return {applied: false, reviewRequired: true};
    }
    recordAccountWriteLifecycle(transaction, barrierRef);
    transaction.update(userRef, updates);
    return {applied: true, reviewRequired: false};
  });
}

module.exports = {applySubscriptionUpdateOrReview};
