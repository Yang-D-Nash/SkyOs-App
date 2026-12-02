"use strict";
const {assertGoogleSubscriptionAccount} = require("./native-subscription-account");
const {nativeSubscriptionProductMap} = require("./native-subscription-catalog");
const {PlayReviewError} = require("./google-play-state");
const {billingFingerprint, assertPlayReconciliation, sameVerifiedFinancialState} = require("./google-play-rtdn-policy");
const {projectGoogleEntitlement} = require("./google-play-projection");
const {prepareGooglePaidPeriod} = require("./paid-ai-store-receipt");
const {isDeepStrictEqual} = require("node:util");
function createRtdnStore(deps, ledger) {
  const {db, now = Date.now, readLifecycle, recordLifecycle, resolveRole, timestamp} = deps;
  async function readContext(tx, lease, binding, state, linkedTokenID) {
    const r = await ledger.check(tx, lease);
    const account = await tx.get(db.collection("playSubscriptionAccounts").doc(binding));
    const uid = account.data()?.uid;
    if (typeof uid !== "string" || !uid || uid.length > 128 || uid.includes("/")) throw new PlayReviewError("account_mapping_missing");
    assertGoogleSubscriptionAccount({uid, purchase: {externalAccountIdentifiers: {obfuscatedExternalAccountId: binding}},
      errorFactory: () => new PlayReviewError("account_mapping_conflict")});
    let barrier;
    try { barrier = await readLifecycle(tx, db, uid); } catch { throw new PlayReviewError("account_lifecycle_blocked"); }
    const userRef = db.collection("users").doc(uid), entitlementRef = userRef.collection("entitlements").doc("ai"), gateRef = db.collection("aiSubscriptionPurchaseGates").doc(uid);
    const user = await tx.get(userRef), entitlement = await tx.get(entitlementRef), gate = await tx.get(gateRef);
    const settings = await tx.get(db.collection("appConfig").doc("paymentMethods"));
    const data = user.data(), previous = entitlement.data() || {};
    if (!user.exists) throw new PlayReviewError("account_missing");
    const role = resolveRole(data.role, data.isAdmin === true, data.email);
    if (!["user", "subadmin"].includes(role) || !["user", "subadmin"].includes(data.role)) throw new PlayReviewError("account_managed");
    if (nativeSubscriptionProductMap(settings.data(), "android")[state.productId] !== state.plan) throw new PlayReviewError("product_configuration_changed");
    assertPlayReconciliation({uid, user: data, entitlement: previous, state, tokenID: lease.tokenID, linkedTokenID, gate: gate.data(), now: now()});
    return {r, uid, barrier, userRef, entitlementRef, gateRef, user: data, previous, gate: gate.data(), role,
      fingerprint: billingFingerprint(data, previous), gateID: gate.data()?.requestID || null};
  }
  async function prepare(lease, binding, state, linkedTokenID) {
    const expected = await db.runTransaction(async tx => { const c = await readContext(tx, lease, binding, state, linkedTokenID); return {uid: c.uid, fingerprint: c.fingerprint, gateID: c.gateID}; });
    // A missing cost proof must close AI spending, not strand an otherwise valid paid purchase without ACK.
    try {
      const paidAiPeriod = await prepareGooglePaidPeriod({...deps, state, tokenID: lease.tokenID});
      return {...expected, paidAiPeriod};
    } catch (error) {
      const reason = error instanceof PlayReviewError ? error.reason : "paid_order_lookup_unavailable";
      return {...expected, paidAiPeriod: null, paidPeriodReview: reason};
    }
  }
  async function apply(lease, binding, state, linkedTokenID, expected) {
    return db.runTransaction(async tx => {
      const c = await readContext(tx, lease, binding, state, linkedTokenID);
      if (c.uid !== expected.uid || c.gateID !== expected.gateID) throw new PlayReviewError("billing_changed_during_verification");
      const recordReview = () => {
        if (expected.paidPeriodReview) tx.set(db.collection("aiSubscriptionReview").doc(`paid_period_${lease.eventID}`), {
          provider: "play_store", eventType: "paid_ai_period", status: "review_required", resolvedUid: c.uid,
          purchaseReference: state.purchaseReference, reason: expected.paidPeriodReview, receivedAt: timestamp(),
        });
      };
      const samePeriod = !expected.paidAiPeriod || isDeepStrictEqual(c.previous.paidAiPeriod, expected.paidAiPeriod);
      if (expected.paidAiPeriod && (expected.paidAiPeriod.purchaseReference !== state.purchaseReference || expected.paidAiPeriod.productId !== state.productId))
        throw new PlayReviewError("paid_order_changed_during_verification");
      if (sameVerifiedFinancialState(c.user, c.previous, state, lease.tokenID)) {
        if (state.status === "active" && c.gate?.status === "reserved" && c.gate.provider === "play_store" && c.gate.productID === state.productId) {
          recordLifecycle(tx, c.barrier);
          tx.update(c.gateRef, {status: "confirmed", updatedAt: timestamp()});
        }
        // Recovery of a missing cost proof is not another plan grant or a reset of individual limits.
        if (!samePeriod) tx.update(c.entitlementRef, {paidAiPeriod: expected.paidAiPeriod,
          updatedAtEpochMillis: now(), updatedAt: timestamp(), version: (c.previous.version || 0) + 1});
        recordReview();
        ledger.complete(tx, lease, c.r, state.status, {uid: c.uid, duplicated: true});
        return {status: state.status, duplicated: true, eventId: c.previous.originEventId};
      }
      if (c.fingerprint !== expected.fingerprint) throw new PlayReviewError("billing_changed_during_verification");
      const projected = projectGoogleEntitlement({...deps, uid: c.uid, user: c.user, previous: c.previous, state,
        paidAiPeriod: expected.paidAiPeriod,
        tokenID: lease.tokenID, eventID: `${lease.source || "play_rtdn"}_${lease.eventID}`, role: c.role, now: now()});
      recordReview();
      recordLifecycle(tx, c.barrier); tx.update(c.userRef, projected.updates);
      tx.set(c.entitlementRef, projected.entitlement, {merge: true});
      tx.set(c.userRef.collection("entitlementEvents").doc(`${lease.source || "play_rtdn"}_${lease.eventID}`), {
        provider: "play_store", eventType: lease.source || "google_play_rtdn", source: "verified_play_api", idempotencyKey: lease.eventID,
        productId: state.productId, status: state.status, purchaseTokenHash: lease.tokenID, createdAt: timestamp(),
      });
      if (state.status === "active" && c.gate?.status === "reserved" && c.gate.provider === "play_store" && c.gate.productID === state.productId) {
        tx.update(c.gateRef, {status: "confirmed", updatedAt: timestamp()});
      }
      ledger.complete(tx, lease, c.r, state.status, {uid: c.uid});
      return {status: state.status};
    });
  }
  return {prepare, apply};
}
module.exports = {createRtdnStore};
