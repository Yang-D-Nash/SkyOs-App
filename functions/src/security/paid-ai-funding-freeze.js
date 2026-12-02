"use strict";
const {hash, normalizePaidPeriod} = require("./paid-ai-period");
const {receiptKey} = require("./paid-ai-funding-policy");
const {termId} = require("./paid-ai-terms");
// Negative provider evidence freezes only an already-bound balance; it never fabricates a zero net receipt.
function createFundingFreeze({db, readLifecycle, recordLifecycle, now = Date.now}) {
  return async ({uid, period, observedAtMillis, reason}) => {
    const normalized = normalizePaidPeriod(period);
    if (!normalized || typeof uid !== "string" || !uid || uid.length > 128 || uid.includes("/") ||
        !Number.isSafeInteger(observedAtMillis) || observedAtMillis <= 0 || observedAtMillis > now() ||
        !["google_order_refund_or_cancellation", "google_order_or_subscription_not_active"].includes(reason)) throw Error("funding_freeze_unverified");
    return db.runTransaction(async tx => {
      const barrier = await readLifecycle(tx, db, uid), term = termId(normalized), key = receiptKey(normalized);
      const ref = db.doc(`users/${uid}/aiPaidFunding/${term}`), claimRef = db.doc(`aiFundingReceiptClaims/${key}`);
      const [user, funding, claim] = await tx.getAll(db.doc(`users/${uid}`), ref, claimRef);
      if (!user.exists) throw Error("paid_account_unavailable");
      if (!funding.exists && !claim.exists) return {status: "review_required", reason: "no_existing_funding"};
      if (!funding.exists || !claim.exists || funding.data().uidHash !== hash(uid) || claim.data().uidHash !== hash(uid) ||
          funding.data().termId !== term || claim.data().termId !== term || funding.data().receiptKey !== key) throw Error("funding_freeze_binding_conflict");
      const c = claim.data(), originalAt = c.observedAtMillis, freezeAt = c.freezeObservedAtMillis ?? 0;
      if (!Number.isSafeInteger(originalAt) || originalAt <= 0 || !Number.isSafeInteger(freezeAt) || freezeAt < 0) throw Error("funding_freeze_state_invalid");
      const last = Math.max(originalAt, freezeAt);
      if (!Number.isSafeInteger(last) || observedAtMillis < last) throw Error("funding_freeze_stale");
      recordLifecycle(tx, barrier);
      tx.update(ref, {status: "frozen", reviewReason: reason});
      tx.update(claimRef, {status: "frozen", freezeObservedAtMillis: observedAtMillis});
      return {status: "frozen", credited: false};
    });
  };
}
module.exports = {createFundingFreeze};
