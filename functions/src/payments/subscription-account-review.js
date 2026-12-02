"use strict";
const {createHash} = require("node:crypto");
const {subscriptionPurchaseIssue} = require("./subscription-purchase-policy");
const {stripeCheckoutSubscriptionStatus} = require("./stripe-subscription-state");
const {resolveStripeEventPeriod} = require("./stripe-subscription-period");
const text = value => typeof value === "string" ? value.trim() : "";
const reference = value => text(value) || text(value?.id);

// Already verified Stripe events only. No provider IO; profile/canonical/event/admission share one commit.
function createSubscriptionEventReconciler({db, timestamp, deleteField, resolveRole, canonicalPayload, capabilities,
  limitsForPlan, limitsForRole, recordLifecycle, now = Date.now}) {
  return async ({uid, expectedUid, updates, event, object}) => {
    if (!/^evt_[A-Za-z0-9_]{1,250}$/.test(text(event?.id)) || !Number.isSafeInteger(event.created) || event.created <= 0)
      throw Error("Verified subscription event has no valid identity/time");
    const id = createHash("sha256").update(event.id).digest("hex"), reviewRef = db.collection("aiSubscriptionReview").doc(id);
    return db.runTransaction(async tx => {
      const review = await tx.get(reviewRef);
      if (review.exists) return {applied: false, reviewRequired: true};
      const barrierRef = uid ? db.collection("accountCommerceLifecycle").doc(uid) : null;
      const userRef = uid ? db.collection("users").doc(uid) : null;
      const canonicalRef = userRef?.collection("entitlements").doc("ai"), eventRef = userRef?.collection("entitlementEvents").doc(`stripe_${id}`);
      const barrier = barrierRef ? await tx.get(barrierRef) : null, user = userRef ? await tx.get(userRef) : null;
      const canonical = canonicalRef ? await tx.get(canonicalRef) : null;
      const gateRef = uid ? db.collection("aiSubscriptionPurchaseGates").doc(uid) : null;
      const gate = gateRef ? await tx.get(gateRef) : null;
      const existing = eventRef ? await tx.get(eventRef) : null;
      const settings = await tx.get(db.collection("appConfig").doc("paymentMethods"));
      const data = user?.data() || {}, previous = canonical?.data() || {}, admission = gate?.data();
      const checkout = object?.mode === "subscription", status = checkout ? stripeCheckoutSubscriptionStatus(event.type, object) :
        event.type === "customer.subscription.deleted" ? "canceled" : text(object?.status);
      const role = resolveRole(data.role, data.isAdmin === true, data.email);
      const subscriptionID = checkout ? reference(object.subscription) : reference(object);
      const period = resolveStripeEventPeriod({event, object, previous, fallbackPriceID: updates.aiSubscriptionPriceId});
      const priceID = period.ok ? period.priceID : "";
      const config = settings.data()?.aiSubscriptions || {};
      const plan = priceID && config.creatorPriceId !== config.studioPriceId ?
        priceID === config.creatorPriceId ? "creator" : priceID === config.studioPriceId ? "studio" : null : null;
      const matchedGate = admission?.status === "reserved" && admission.provider === "stripe" && admission.productID === priceID &&
        (checkout ? admission.checkout?.sessionId === object.id || (text(object?.metadata?.purchaseRequestID) && object.metadata.purchaseRequestID === admission.requestID) :
          data.aiSubscriptionStripeSubscriptionId === subscriptionID);
      let reason = !uid || !user?.exists ? "account_missing" : null;
      if (barrier?.exists && barrier.data().status !== "active") reason = "account_lifecycle_blocked";
      if (expectedUid && uid && expectedUid !== uid) reason = "account_mapping_conflict";
      if (!reason && (!["user", "subadmin"].includes(role) || !["user", "subadmin"].includes(data.role))) reason = "account_managed";
      if (!reason && !period.ok) reason = period.reason;
      if (!reason && !plan) reason = "stripe_product_unmapped";
      if (!reason && !["active", "trialing", "past_due", "expired", "canceled", "checkout_pending", "inactive", "unpaid", "paused", "incomplete", "incomplete_expired"].includes(status)) reason = "stripe_status_unknown";
      if (!reason && admission?.status === "reserved" && !matchedGate) reason = "admission_conflict";
      const foreign = [data.aiSubscriptionProvider, previous.provider].some(provider => provider && provider !== "stripe");
      if (!reason && foreign && (!matchedGate || subscriptionPurchaseIssue({user: data, entitlement: canonical?.exists ? previous : null, nowMs: now()}))) reason = "provider_conflict";
      if (!reason && data.aiSubscriptionStripeCustomerId && reference(object.customer) !== data.aiSubscriptionStripeCustomerId) reason = "customer_binding_conflict";
      if (!reason && data.aiSubscriptionStripeSubscriptionId && subscriptionID && subscriptionID !== data.aiSubscriptionStripeSubscriptionId) reason = "subscription_binding_conflict";
      if (!reason && !matchedGate && (data.aiSubscriptionProvider !== "stripe" ||
          !(checkout ? data.aiSubscriptionStripeCheckoutSessionId === object.id : data.aiSubscriptionStripeSubscriptionId === subscriptionID))) reason = "stripe_purchase_unbound";
      if (!reason && Number(previous.stripeEventCreatedAtSeconds || 0) > event.created) reason = "stripe_event_stale";
      if (!reason && checkout && [data.aiSubscriptionStatus, previous.status].some(value => value === "active") && status !== "active") reason = "checkout_cannot_revoke_active_subscription";
      if (!reason && previous.stripeEventCreatedAtSeconds === event.created && previous.stripeEventId !== event.id &&
          previous.status !== status && previous.status !== "checkout_pending") reason = "stripe_event_order_ambiguous";
      if (existing?.exists && !reason) return {applied: false, reviewRequired: false, duplicated: true, status, plan};
      if (reason) {
        tx.create(reviewRef, {provider: "stripe", providerEventId: event.id, eventType: String(event.type || "").slice(0, 160),
          providerCreatedAtSeconds: event.created, resolvedUid: uid || null, expectedUid: expectedUid || null,
          reason, status: "review_required", objectId: reference(object).slice(0, 255) || null,
          customerId: reference(object.customer).slice(0, 255) || null, subscriptionId: subscriptionID.slice(0, 255) || null,
          receivedAt: timestamp()});
        return {applied: false, reviewRequired: true};
      }
      const active = ["active", "trialing"].includes(status);
      const end = period.end;
      const effective = {...updates, aiSubscriptionStatus: status, aiSubscriptionPlan: plan, aiSubscriptionProvider: "stripe",
        aiSubscriptionProductId: priceID, aiSubscriptionPriceId: priceID, aiSubscriptionStoreEnvironment: event.livemode === true ? "production" : "test",
        aiSubscriptionStripeSubscriptionId: subscriptionID || deleteField(),
        aiSubscriptionStripeCustomerId: reference(object.customer) || deleteField(),
        aiSubscriptionCurrentPeriodEndEpochSeconds: end > 0 ? end : deleteField(),
        aiSubscriptionPlayTokenHash: deleteField(), aiSubscriptionOriginalTransactionId: deleteField(), aiSubscriptionTransactionId: deleteField()};
      if (data.aiSubscriptionStatus === status) delete effective.aiSubscriptionActivatedAt;
      const limitKeys = Object.keys(limitsForPlan(plan));
      for (const key of limitKeys) delete effective[key];
      if (data.aiSubscriptionStatus !== status || data.aiSubscriptionPlan !== plan) Object.assign(effective, active ? limitsForPlan(plan) : limitsForRole(role));
      recordLifecycle(tx, barrierRef); tx.update(userRef, effective);
      const projected = canonicalPayload({provider: "stripe", source: "stripe_webhook", status, plan: active ? plan : null,
        productId: priceID, purchaseReference: subscriptionID || reference(object), periodEndEpochSeconds: end,
        periodStartEpochSeconds: period.start,
        environment: event.livemode === true ? "production" : "test", paidAiPeriod: null,
        capabilities: capabilities({plan: active ? plan : null, status, role}), updatedAtEpochMillis: now()},
      {originEventId: `stripe_${id}`, version: (previous.version || 0) + 1});
      tx.set(canonicalRef, {...projected, stripeEventCreatedAtSeconds: event.created, stripeEventId: event.id}, {merge: true});
      tx.create(eventRef, {provider: "stripe", providerEventId: event.id, eventType: event.type, status,
        stripeApiVersion: period.apiVersion, stripePeriodSource: period.source, createdAt: timestamp()});
      if (matchedGate && (active || (checkout && event.type === "checkout.session.expired")))
        tx.update(gateRef, {status: active ? "confirmed" : "canceled", updatedAt: timestamp()});
      return {applied: true, reviewRequired: false, status, plan};
    });
  };
}
module.exports = {createSubscriptionEventReconciler};
