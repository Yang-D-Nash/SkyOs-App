"use strict";

const {planInventoryReservation} = require("./merch-inventory");
const {CLOSED_STATE} = require("./merch-checkout-request-policy");

/** Atomic order, inventory, private financials and optional request mapping. No provider IO here. */
function createMerchOrderPersistence({firestore, HttpsError, readOrderLifecycle, recordOrderLifecycle}) {
  return async (orderRef, orderData, financialSnapshot, request = null) => {
    const financialRef = firestore.collection("orderFinancials").doc(orderRef.id);
    return firestore.runTransaction(async (tx) => {
      const lifecycle = await readOrderLifecycle(tx, firestore, orderData.orderOwnerUid);
      if (request) {
        const existing = await tx.get(request.ref);
        if (existing.exists) {
          const data = existing.data();
          if (data.ownerUID === orderData.orderOwnerUid && data.state === CLOSED_STATE) {
            throw new HttpsError("failed-precondition", "Diese Checkout-Anfrage wurde ohne Bestellung geschlossen.",
              {reason: "checkout_request_closed"});
          }
          if (data.ownerUID !== orderData.orderOwnerUid || data.fingerprint !== request.data.fingerprint || data.orderID !== orderRef.id) {
            throw new HttpsError("already-exists", "Diese Anfrage-ID gehört bereits zu einer anderen Checkout-Auswahl.");
          }
          return false; // No second inventory reservation, no financial/order overwrite.
        }
        const collision = await tx.get(orderRef);
        if (collision.exists) throw new HttpsError("failed-precondition", "Checkout-Zuordnung benötigt Prüfung.");
      }
      const ids = [...new Set(orderData.items.map((item) => item.productId))];
      const products = new Map();
      for (const id of ids) products.set(id, (await tx.get(firestore.collection("merchandise").doc(id))).data());
      let plan;
      try { plan = planInventoryReservation(orderData.items, products); }
      catch (_) { throw new HttpsError("failed-precondition", "Der Bestand hat sich geändert. Bitte Warenkorb aktualisieren."); }
      recordOrderLifecycle(tx, lifecycle, orderRef.id);
      for (const [id, product] of plan.updates) {
        tx.update(firestore.collection("merchandise").doc(id), {
          stockQuantity: product.stockQuantity ?? null, variants: product.variants || [],
        });
      }
      tx.set(orderRef, {...orderData, inventoryReservations: plan.reservations,
        inventoryReservationStatus: orderData.paymentStatus === "confirmed" ? "consumed" : "reserved"});
      tx.set(financialRef, {...financialSnapshot, orderId: orderRef.id,
        orderOwnerUid: orderData.orderOwnerUid, paymentStatus: orderData.paymentStatus});
      if (request) tx.create(request.ref, request.data);
      return true;
    });
  };
}

/** Only for an already authorized deleting account; ordinary orders/financials remain untouched. */
function createMerchCheckoutRequestCleanup({firestore, HttpsError, now = Date.now}) {
  return async ({uid, operationId}) => {
    if (!uid || !operationId) throw new HttpsError("failed-precondition", "Löschoperation fehlt.");
    const markerRef = firestore.collection("accountCommerceLifecycle").doc(uid);
    const query = firestore.collection("merchCheckoutRequests").where("ownerUID", "==", uid).limit(100);
    const directQuery = firestore.collection("merchDirectOrderRequests").where("ownerUID", "==", uid).limit(100);
    const deadline = now() + 15000;
    while (true) {
      if (now() >= deadline) throw new HttpsError("deadline-exceeded", "Anfragebereinigung muss fortgesetzt werden.");
      const count = await firestore.runTransaction(async (tx) => {
        const marker = await tx.get(markerRef);
        if (marker.data()?.status !== "deleting" || marker.data()?.operationId !== operationId) {
          throw new HttpsError("aborted", "Kontolöschoperation wurde verändert.");
        }
        const page = await tx.get(query);
        const directPage = await tx.get(directQuery);
        tx.update(markerRef, {leaseUntilMillis: now() + 5 * 60000});
        for (const doc of page.docs) tx.delete(doc.ref);
        for (const doc of directPage.docs) tx.delete(doc.ref);
        return page.size + directPage.size;
      });
      if (count < 100) return;
    }
  };
}

module.exports = {createMerchOrderPersistence, createMerchCheckoutRequestCleanup};
