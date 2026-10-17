"use strict";

const policy = require("./merch-checkout-request-policy");

/** Serializes a terminal no-order marker against the SAME document read by order persistence.
 * No Stripe call, no inventory release, no cancellation of accepted orders or charges.
 */
function createMerchCheckoutRequestClosure({firestore, HttpsError, readOrderLifecycle,
  recordAccountWriteLifecycle, now = Date.now}) {
  return async ({uid, requestID, protocolVersion}) => {
    if (protocolVersion !== policy.REQUEST_PROTOCOL_VERSION) {
      throw new HttpsError("failed-precondition", "Ältere Checkout-Anfragen müssen über Bestellungen oder Support geprüft werden.");
    }
    const key = policy.requestKey(uid, requestID, HttpsError);
    const ref = firestore.collection(policy.COLLECTION).doc(key);
    const orderRef = firestore.collection("orders").doc(`checkout_${key}`);
    const financialRef = firestore.collection("orderFinancials").doc(orderRef.id);
    return firestore.runTransaction(async (tx) => {
      const barrier = await readOrderLifecycle(tx, firestore, uid);
      const request = await tx.get(ref);
      const order = await tx.get(orderRef);
      const financials = await tx.get(financialRef);
      const data = request.data();
      if (request.exists && data.ownerUID !== uid) {
        throw new HttpsError("permission-denied", "Anfrage gehört nicht zu diesem Konto.");
      }
      if (order.exists || financials.exists) {
        if (!request.exists || data.orderID !== orderRef.id || !order.exists || order.data().orderOwnerUid !== uid ||
            data.state === policy.CLOSED_STATE || (financials.exists && financials.data().orderOwnerUid !== uid)) {
          throw new HttpsError("failed-precondition", "Bestellzuordnung benötigt Supportprüfung.");
        }
        return {found: true, state: "order_exists", checkoutRequestID: requestID.toLowerCase(),
          checkoutRequestProtocolVersion: policy.REQUEST_PROTOCOL_VERSION};
      }
      if (request.exists) {
        if (data.orderID !== orderRef.id) {
          throw new HttpsError("failed-precondition", "Anfragezuordnung benötigt Supportprüfung.");
        }
        const receipt = policy.closureReceipt(data, uid, requestID, HttpsError);
        if (receipt) return receipt;
        // A prepared mapping without its order is inconsistent, NOT evidence of no order/payment.
        throw new HttpsError("failed-precondition", "Bestehende Zahlungsanfrage benötigt Supportprüfung.");
      }
      const closed = {ownerUID: uid, orderID: orderRef.id, state: policy.CLOSED_STATE,
        closureVersion: policy.CLOSURE_VERSION, requestProtocolVersion: policy.REQUEST_PROTOCOL_VERSION,
        closedAtMillis: now()};
      recordAccountWriteLifecycle(tx, barrier);
      tx.create(ref, closed);
      return policy.closureReceipt(closed, uid, requestID, HttpsError);
    });
  };
}

module.exports = {createMerchCheckoutRequestClosure};
