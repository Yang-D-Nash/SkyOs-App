"use strict";
const {describeDirectRequest} = require("./merch-direct-request-policy");

/** Durable mapping is committed with order, private financials and inventory by the existing transaction. */
function createDirectOrderHandler({firestore, HttpsError, normalize, finalize, persist}) {
  return async (payload, auth) => {
    if (!auth?.uid) throw new HttpsError("unauthenticated", "Bitte anmelden.");
    const {directOrderRequestID, ...intent} = payload || {};
    let descriptor;
    try { descriptor = describeDirectRequest({uid: auth.uid, requestID: directOrderRequestID, intent}); }
    catch (_) { throw new HttpsError("invalid-argument", "Gesicherte Bestellanfrage fehlt oder ist ungültig."); }
    const ref = firestore.collection("merchDirectOrderRequests").doc(descriptor.orderID);
    const existing = await ref.get();
    if (existing.exists) {
      const saved = existing.data();
      if (saved.ownerUID !== auth.uid || saved.fingerprint !== descriptor.fingerprint || saved.orderID !== descriptor.orderID) {
        throw new HttpsError("already-exists", "Diese Vorgangs-ID gehört zu einer anderen Auswahl.");
      }
      return {orderId: descriptor.orderID, replayed: true};
    }
    const {orderData, financialSnapshot} = await normalize(intent, auth);
    const finalOrderData = finalize(orderData);
    await persist(firestore.collection("orders").doc(descriptor.orderID), finalOrderData,
        {...financialSnapshot, paymentStatus: finalOrderData.paymentStatus}, {ref, data: descriptor});
    return {orderId: descriptor.orderID};
  };
}
module.exports = {createDirectOrderHandler};
