"use strict";

const {normalizeManualFulfillment, assertManualTransition} = require("./manual-fulfillment");
const {createHash} = require("node:crypto");

// Inject infrastructure so business orchestration does not depend on the global entry point.
function createManualFulfillmentHandler({firestore, serverTimestamp, HttpsError, assertCallableSecurity, assertOwner, getRuntimeConfig,
  readAccountWriteLifecycle, recordAccountWriteLifecycle}) {
  return async (request) => {
    await assertCallableSecurity(request, "saveManualMerchFulfillment");
    await assertOwner(request.auth);
    const runtime = await getRuntimeConfig();
    if (runtime.lockdown === true || runtime.userWritesEnabled === false) throw new HttpsError("failed-precondition", "Schreibzugriffe sind gesperrt.");
    let input;
    try { input = normalizeManualFulfillment(request.data || {}); }
    catch (error) { throw new HttpsError("invalid-argument", error.message); }
    const orderRef = firestore.collection("orders").doc(input.orderId);
    const privateRef = firestore.collection("manualMerchFulfillment").doc(input.orderId);
    return firestore.runTransaction(async (transaction) => {
      const orderSnapshot = await transaction.get(orderRef);
      const previousSnapshot = await transaction.get(privateRef);
      const order = orderSnapshot.data();
      const previous = previousSnapshot.data() || {};
      const actorBarrier = await readAccountWriteLifecycle(transaction, firestore, request.auth.uid);
      const supplierKey = input.status !== "preparing" ?
        createHash("sha256").update(input.supplierReference.toUpperCase()).digest("hex") : null;
      const supplierRef = supplierKey ? firestore.collection("manualMerchSupplierRefs").doc(supplierKey) : null;
      const supplierSnapshot = supplierRef ? await transaction.get(supplierRef) : null;
      if (!order || order.fulfillmentProvider !== "manual") throw new HttpsError("failed-precondition", "Nur vorhandene Bestellungen mit manueller Abwicklung koennen bearbeitet werden.");
      if (order.paymentStatus !== "confirmed" || order.refunded === true || order.refundStatus || order.cancelled === true ||
          /refund|cancel|disput|chargeback/i.test(String(order.status || "")) ||
          /refund|cancel|disput|chargeback/i.test(String(order.stripeCheckoutStatus || ""))) {
        throw new HttpsError("failed-precondition", "Zahlungs-/Erstattungsstatus muss zuerst geklaert werden.");
      }
      if (order.shopifyOrderId || order.shopifyOrderName || order.shopifySyncStatus === "submitted") {
        throw new HttpsError("failed-precondition", "Historische externe Uebergabe zuerst abgleichen.");
      }
      if ((previous.revision || 0) !== input.expectedRevision) throw new HttpsError("aborted", "Inzwischen bearbeitet. Neu laden, nicht blind wiederholen.");
      if (previous.status && previous.status !== "preparing" && previous.supplierReference !== input.supplierReference) {
        throw new HttpsError("failed-precondition", "Die bereits zugeordnete PODpartner-Bestellnummer darf nicht ersetzt werden. Falsche Zuordnung muss gesondert geprueft werden.");
      }
      if (supplierSnapshot?.exists && supplierSnapshot.data().orderId !== input.orderId) {
        throw new HttpsError("already-exists", "Diese PODpartner-Bestellnummer ist bereits einer anderen App-Bestellung zugeordnet.");
      }
      try { assertManualTransition(previous.status, input.status); }
      catch (error) { throw new HttpsError("failed-precondition", error.message); }
      const revision = input.expectedRevision + 1;
      const {orderId, expectedRevision, ...fields} = input;
      const shippingCarrier = input.shippingCarrier ?? previous.shippingCarrier ?? "";
      const record = {...fields, shippingCarrier, revision, updatedBy: request.auth.uid, updatedAt: serverTimestamp()};
      recordAccountWriteLifecycle(transaction, actorBarrier);
      if (supplierRef && !supplierSnapshot.exists) {
        transaction.create(supplierRef, {orderId: input.orderId, createdAt: serverTimestamp()});
      }
      transaction.set(privateRef, record);
      transaction.create(privateRef.collection("history").doc(String(revision)), record);
      // Public order only receives fulfillment information, never costs or supplier reference.
      const publicUpdate = {fulfillmentStatus: `manual_${input.status}`, trackingNumber: input.trackingNumber,
        trackingURL: input.trackingURL, shippingCarrier, isCompleted: input.status === "completed"};
      if (Object.entries(publicUpdate).some(([key, value]) => (order[key] ?? (key === "isCompleted" ? false : "")) !== value)) {
        transaction.update(orderRef, {...publicUpdate, fulfillmentUpdatedAt: serverTimestamp()});
      }
      return {saved: true, revision};
    });
  };
}

module.exports = {createManualFulfillmentHandler};
