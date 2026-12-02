"use strict";
const {createHash} = require("node:crypto");
const {nativeSubscriptionProductMap} = require("./native-subscription-catalog");
const {appleObservationFields} = require("./apple-current-proof");
const {assertAppleReconciliation, sameAppleFinancialState, sameAppleProof} = require("./apple-reconciliation-policy");

// Only verified, account-bound decoded receipts enter this store. No Apple/network IO here.
function createAppleNativeStore({db, HttpsError, now = Date.now, readLifecycle, recordLifecycle, resolveRole,
  timestamp, deleteField, canonicalPayload, capabilities, limitsForPlan, limitsForRole}) {
  const fail = reason => { throw new HttpsError("failed-precondition",
    "Der App-Store-Kauf benötigt einen sicheren Abgleich. Status prüfen oder Support kontaktieren; nicht erneut kaufen.", {reason}); };
  async function apply({uid, state}) {
    if (!uid) throw new HttpsError("unauthenticated", "Anmeldung erforderlich.");
    return db.runTransaction(async tx => {
      const barrier = await readLifecycle(tx, db, uid);
      const userRef = db.collection("users").doc(uid), entitlementRef = userRef.collection("entitlements").doc("ai");
      const gateRef = db.collection("aiSubscriptionPurchaseGates").doc(uid);
      const user = await tx.get(userRef), entitlement = await tx.get(entitlementRef), gate = await tx.get(gateRef);
      const settings = await tx.get(db.collection("appConfig").doc("paymentMethods"));
      if (!user.exists) throw new HttpsError("not-found", "Kontoprofil fehlt.");
      const data = user.data(), previous = entitlement.data() || {}, admission = gate.data();
      const role = resolveRole(data.role, data.isAdmin === true, data.email);
      if (!["user", "subadmin"].includes(role) || !["user", "subadmin"].includes(data.role)) fail("account_managed");
      if (state?.status === "inactive" && !state.productId) {
        if (data.aiSubscriptionProvider !== "app_store" && previous.provider !== "app_store") return {ignored: true};
        fail("apple_verified_receipt_missing"); // Empty client collection is not authoritative revocation.
      }
      assertAppleReconciliation({uid, user: data, previous, gate: admission, state, now: now(), fail});
      if (nativeSubscriptionProductMap(settings.data(), "ios")[state.productId] !== state.plan) fail("product_configuration_changed");
      const active = state.status === "active", same = sameAppleFinancialState(data, previous, state);
      const confirm = active && admission?.status === "reserved" && admission.provider === "app_store" && admission.productID === state.productId;
      const observation = appleObservationFields(state, previous);
      if (same && sameAppleProof(previous, state) && !confirm) {
        tx.set(entitlementRef, observation, {merge: true}); // Monotonic read watermark, no event/limit reset.
        return {duplicated: true, eventId: previous.originEventId};
      }
      const eventId = "apple_native_" + createHash("sha256").update(JSON.stringify([uid, state.transactionId, state.status,
        state.signedAtEpochMillis, state.currentPeriodEndEpochSeconds, state.currentStatusProof.stateHash,
        state.currentStatusProof.statusCode, state.currentStatusProof.renewalSignedAt])).digest("hex");
      recordLifecycle(tx, barrier);
      if (!same) {
        const limitsChanged = data.aiSubscriptionStatus !== state.status || data.aiSubscriptionPlan !== state.plan;
        tx.update(userRef, {...(limitsChanged ? active ? limitsForPlan(state.plan) : limitsForRole(role) : {}),
          aiSubscriptionStatus: state.status, aiSubscriptionPlan: state.plan, aiSubscriptionProvider: "app_store",
          aiSubscriptionSourcePlatform: "ios", aiSubscriptionProductId: state.productId,
          aiSubscriptionStoreEnvironment: state.environment, aiSubscriptionOriginalTransactionId: state.originalTransactionId,
          aiSubscriptionTransactionId: state.transactionId, aiSubscriptionCurrentPeriodEndEpochSeconds: state.currentPeriodEndEpochSeconds,
          aiSubscriptionPriceId: deleteField(), aiSubscriptionPlayTokenHash: deleteField(),
          aiSubscriptionCheckoutExpiresAtEpochSeconds: deleteField(), aiSubscriptionCancelAtPeriodEnd: state.cancelAtPeriodEnd === true,
          aiSubscriptionUpdatedAt: timestamp(), ...(active && data.aiSubscriptionStatus !== "active" ? {aiSubscriptionActivatedAt: timestamp()} : {})});
      }
      if (!same || !sameAppleProof(previous, state)) {
        const canonical = canonicalPayload({provider: "app_store", source: "ios", status: state.status,
          plan: active ? state.plan : null, productId: state.productId,
          periodStartEpochSeconds: state.currentPeriodStartEpochSeconds || 0, periodEndEpochSeconds: state.currentPeriodEndEpochSeconds,
          environment: state.environment, originalTransactionId: state.originalTransactionId, purchaseReference: state.transactionId,
          paidAiPeriod: active ? state.paidAiPeriod || null : null, capabilities: capabilities({plan: active ? state.plan : null, status: state.status, role}),
          updatedAtEpochMillis: now()}, {originEventId: eventId, version: (previous.version || 0) + 1});
        tx.set(entitlementRef, {...canonical, ...observation, appleSignedAtEpochMillis: state.signedAtEpochMillis}, {merge: true});
        tx.set(userRef.collection("entitlementEvents").doc(eventId), {provider: "app_store", eventType: "ios_sync",
          source: "app_store_current_status", productId: state.productId, status: state.status,
          appleStatusCode: state.currentStatusProof.statusCode, appleReportedStatusCode: state.currentStatusProof.reportedStatusCode,
          checkedAtEpochMillis: state.currentStatusProof.checkedAt,
          externalEventId: state.transactionId, idempotencyKey: eventId, createdAt: timestamp()});
      }
      if (confirm) tx.update(gateRef, {status: "confirmed", updatedAt: timestamp()});
      return {eventId, duplicated: same};
    });
  }
  return {apply};
}
module.exports = {createAppleNativeStore};
