"use strict";

const crypto = require("crypto");
const admin = require("firebase-admin");
const {HttpsError} = require("firebase-functions/v2/https");
const {assertSubscriptionDeletionReviewed} = require("./account-subscription-review");
const {UPLOAD_SLOT_COLLECTION} = require("./constants");

const COLLECTION = "accountCommerceLifecycle";
const LEASE_MS = 5 * 60 * 1000;

function lifecycleRef(firestore, uid) {
  return firestore.collection(COLLECTION).doc(uid);
}

async function assertAccountWritesAllowed(uid) {
  if (!uid) throw new HttpsError("unauthenticated", "Bitte melde dich an.");
  const snapshot = await lifecycleRef(admin.firestore(), uid).get();
  if (snapshot.exists && snapshot.data().status !== "active") {
    throw new HttpsError("failed-precondition", "Das Konto wird geloescht oder muss geprueft werden. Neue Aktionen sind gesperrt.",
        {reason: "account_deletion_in_progress"});
  }
}

/** Read before any writes in the order transaction. Every order touches this barrier. */
async function readOrderLifecycle(transaction, firestore, uid) {
  if (!uid) throw new HttpsError("unauthenticated", "Konto fuer Bestellung fehlt.");
  const ref = lifecycleRef(firestore, uid);
  const snapshot = await transaction.get(ref);
  if (snapshot.exists && snapshot.data().status !== "active") {
    throw new HttpsError("failed-precondition", "Fuer dieses Konto laeuft eine Kontoloeschung. Neue Schreibaktionen sind gesperrt.",
        {reason: "account_deletion_in_progress"});
  }
  return ref;
}

function recordAccountWriteLifecycle(transaction, ref) {
  transaction.set(ref, {status: "active", updatedAt: admin.firestore.FieldValue.serverTimestamp()}, {merge: true});
}

async function updateExistingAccountData(uid, updates) {
  const firestore = admin.firestore();
  await firestore.runTransaction(async (transaction) => {
    const barrier = await readOrderLifecycle(transaction, firestore, uid);
    const userRef = firestore.collection("users").doc(uid);
    const user = await transaction.get(userRef);
    if (!user.exists) throw new HttpsError("not-found", "Konto wurde nicht gefunden.");
    recordAccountWriteLifecycle(transaction, barrier);
    transaction.update(userRef, updates);
  });
}

/** Write only after all transaction reads. Serializes order creation against deletion. */
function recordOrderLifecycle(transaction, ref, orderId) {
  transaction.set(ref, {
    status: "active",
    lastOrderId: orderId,
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });
}

async function beginAccountDeletion(firestore, uid, email, now = Date.now()) {
  const operationId = crypto.randomUUID();
  const ref = lifecycleRef(firestore, uid);
  return firestore.runTransaction(async (transaction) => {
    const marker = await transaction.get(ref);
    const state = marker.data();
    if (marker.exists && state.status === "completed") return {operationId: null, completed: true};
    if (marker.exists && state.status === "deleting") {
      const lease = state.leaseUntilMillis;
      if (!Number.isSafeInteger(lease) || lease > now) {
        throw new HttpsError("aborted", "Die Kontoloeschung laeuft bereits. Bitte spaeter erneut versuchen.",
            {reason: "account_deletion_in_progress"});
      }
    } else if (marker.exists && !["active", "cleanup_failed"].includes(state.status)) {
      throw new HttpsError("failed-precondition", "Der Kontostatus muss vom Support geprueft werden.",
          {reason: "account_deletion_state_review"});
    }

    const orders = await transaction.get(firestore.collection("orders").where("orderOwnerUid", "==", uid).limit(1));
    const legacy = email ? await transaction.get(firestore.collection("orders").where("userEmail", "==", email).limit(1)) : null;
    const financials = await transaction.get(firestore.collection("orderFinancials").where("orderOwnerUid", "==", uid).limit(1));
    if (!orders.empty || (legacy && !legacy.empty) || !financials.empty) {
      throw new HttpsError("failed-precondition", "Bestell- oder Finanzdaten erfordern eine gepruefte Kontoloeschung ueber den Support.",
          {reason: "account_deletion_requires_order_review"});
    }
    const user = await transaction.get(firestore.collection("users").doc(uid));
    const entitlement = await transaction.get(firestore.collection("users").doc(uid).collection("entitlements").doc("ai"));
    const admission = await transaction.get(firestore.collection("aiSubscriptionPurchaseGates").doc(uid));
    if (admission.exists && !["confirmed", "canceled"].includes(admission.data().status)) {
      throw new HttpsError("failed-precondition", "Offenen Storevorgang zuerst wiederherstellen bzw. über Support prüfen.",
          {reason: "account_deletion_requires_subscription_review"});
    }
    assertSubscriptionDeletionReviewed(user.data() || {}, entitlement.data() || {}, now);
    // storage.rules no longer reads this lifecycle doc (Storage rules may read at most two Firestore docs),
    // so deletion revokes every approved upload slot; the rules require status "approved".
    const openSlots = await transaction.get(firestore.collection(UPLOAD_SLOT_COLLECTION)
        .where("ownerUid", "==", uid).where("status", "==", "approved"));
    openSlots.docs.forEach((slot) => transaction.update(slot.ref, {
      status: "revoked",
      revokedAt: admin.firestore.FieldValue.serverTimestamp(),
    }));
    transaction.set(ref, {
      status: "deleting",
      operationId,
      leaseUntilMillis: now + LEASE_MS,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return {operationId, completed: false};
  });
}

/** Never release the checkout barrier after partial cleanup. Only deletion can resume. */
async function finishAccountDeletion(firestore, uid, operationId, succeeded) {
  const ref = lifecycleRef(firestore, uid);
  await firestore.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    if (!snapshot.exists || snapshot.data().operationId !== operationId || snapshot.data().status !== "deleting") {
      throw new HttpsError("aborted", "Kontoloeschung braucht einen erneuten Statusabgleich.");
    }
    transaction.set(ref, {
      status: succeeded ? "completed" : "cleanup_failed",
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      leaseUntilMillis: admin.firestore.FieldValue.delete(),
    }, {merge: true});
  });
}

module.exports = {readOrderLifecycle, recordOrderLifecycle, beginAccountDeletion, finishAccountDeletion,
  assertAccountWritesAllowed, readAccountWriteLifecycle: readOrderLifecycle, recordAccountWriteLifecycle,
  updateExistingAccountData};
