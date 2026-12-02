"use strict";
const {extractStripeCheckoutIdentifiers, deriveStripeCheckoutStatus, formatStripeShippingAddress,
  shouldConfirmPaymentFromStripeEvent, normalizeHostedCheckoutMethod} = require("./stripe-checkout");
const EVENTS = new Set(["checkout.session.completed", "checkout.session.async_payment_succeeded",
  "checkout.session.async_payment_failed", "checkout.session.expired"]);
const TERMINAL = new Set(["confirmed", "inventory_review_required"]);
const text = value => typeof value === "string" ? value.trim() : "";

// Input must already be signature verified. No Stripe calls; all state checks and writes share one transaction.
function createStripeMerchReconciler({db, timestamp, deleteField, releaseInventory}) {
  async function reconcile(event) {
    const type = event?.type, session = event?.data?.object;
    if (!EVENTS.has(type)) return {statusCode: 200, body: {received: true, ignored: true}};
    const orderID = text(session?.metadata?.orderId) || text(session?.client_reference_id);
    if (!/^[A-Za-z0-9_-]{1,128}$/.test(orderID) || !text(session?.id))
      return {statusCode: 200, body: {received: true, ignored: true}};
    const orderRef = db.collection("orders").doc(orderID), financialRef = db.collection("orderFinancials").doc(orderID);
    const identifiers = extractStripeCheckoutIdentifiers(session);
    const result = await db.runTransaction(async tx => {
      const snapshot = await tx.get(orderRef), financial = await tx.get(financialRef);
      if (!snapshot.exists) return {statusCode: 503, body: {received: false, retry: true}};
      const order = snapshot.data();
      if (order.paymentProvider !== "stripe") return {statusCode: 200, body: {received: true, ignored: true}};
      if (!order.stripeCheckoutSessionId && order.stripeCheckoutStatus === "creating")
        return {statusCode: 503, body: {received: false, retry: true}};
      if (text(session.id) !== text(order.stripeCheckoutSessionId)) return {statusCode: 200, body: {received: true, ignored: true}};
      // Missing/misbound private snapshot is a repair case, never silently recreate financial evidence.
      if (!financial.exists || !text(order.orderOwnerUid) || financial.data().orderOwnerUid !== order.orderOwnerUid ||
          financial.data().paymentStatus !== order.paymentStatus)
        return {statusCode: 503, body: {received: false, retry: true, reviewRequired: true}};
      if (TERMINAL.has(order.paymentStatus)) return {statusCode: 200, body: {received: true, duplicate: true}};
      if (["cancelled", "canceled", "refunded"].includes(order.paymentStatus))
        return {statusCode: 200, body: {received: true, confirmed: false, reviewRequired: true}};
      const checkoutStatus = deriveStripeCheckoutStatus(type, session);
      const common = {stripeCheckoutSessionId: identifiers.sessionId,
        ...(identifiers.paymentIntentId ? {stripePaymentIntentId: identifiers.paymentIntentId} : {})};
      if (shouldConfirmPaymentFromStripeEvent(type, session)) {
        const expectedAmountMinor = typeof order.totalAmount === "number" && Number.isFinite(order.totalAmount) ? Math.round(order.totalAmount * 100) : null;
        const receivedAmountMinor = session.amount_total;
        const expectedCurrency = text(order.currency).toLowerCase(), receivedCurrency = text(session.currency).toLowerCase();
        const amountMatches = Number.isSafeInteger(expectedAmountMinor) && expectedAmountMinor >= 0 &&
          Number.isSafeInteger(receivedAmountMinor) && receivedAmountMinor === expectedAmountMinor;
        const currencyMatches = /^[a-z]{3}$/.test(expectedCurrency) && receivedCurrency === expectedCurrency;
        if (!amountMatches || !currencyMatches) {
          tx.update(orderRef, {paymentStatus: "verification_failed", stripeCheckoutStatus: "verification_failed",
            paymentFailureReason: "Stripe-Betrag oder Währung stimmen nicht mit der Bestellung überein.",
            paymentVerification: {sessionMatches: true, amountMatches, currencyMatches,
              receivedAmountMinor: Number.isSafeInteger(receivedAmountMinor) ? receivedAmountMinor : null,
              expectedAmountMinor, expectedCurrency, receivedCurrency, checkedAt: timestamp()}});
          tx.update(financialRef, {paymentStatus: "verification_failed", updatedAt: timestamp()});
          return {statusCode: 200, body: {received: true, confirmed: false, verificationFailed: true}};
        }
        const paymentMethod = normalizeHostedCheckoutMethod(order.paymentMethod) || "Stripe";
        const inventoryReview = order.inventoryReservationStatus === "released";
        tx.update(orderRef, {...common, paymentMethod,
          paymentStatus: inventoryReview ? "inventory_review_required" : "confirmed",
          ...(inventoryReview ? {paymentFailureReason: "Zahlung nach Bestandsfreigabe. Bestand und Erstattung prüfen."} : {
            paymentConfirmedAt: timestamp(), paymentConfirmedByUid: deleteField(), paymentConfirmedByEmail: deleteField(),
            inventoryReservationStatus: "consumed", paymentFailureReason: deleteField(),
            stripeCheckoutStatus: checkoutStatus, ...formatStripeShippingAddress(session.shipping_details)}),
          paymentReference: identifiers.paymentIntentId || identifiers.sessionId});
        tx.update(financialRef, {paymentStatus: inventoryReview ? "inventory_review_required" : "confirmed", paymentProvider: "stripe",
          paymentMethod, verifiedAmountMinor: receivedAmountMinor, verifiedCurrency: receivedCurrency,
          paymentVerifiedAt: timestamp(), updatedAt: timestamp()});
        return {statusCode: 200, body: {received: true, confirmed: !inventoryReview, inventoryReviewRequired: inventoryReview}};
      }
      if (["checkout.session.expired", "checkout.session.async_payment_failed"].includes(type)) {
        if (["expired", "failed", "cancelled", "refunded"].includes(order.paymentStatus))
          return {statusCode: 200, body: {received: true, duplicate: true}};
        const released = await releaseInventory(tx, order);
        const paymentStatus = type === "checkout.session.expired" ? "expired" : "failed";
        tx.update(orderRef, {...common, paymentStatus, stripeCheckoutStatus: checkoutStatus,
          ...(released ? {inventoryReservationStatus: "released"} : {}),
          paymentFailureReason: paymentStatus === "expired" ? "Stripe Checkout ist abgelaufen." : "Zahlung nicht abgeschlossen."});
        tx.update(financialRef, {paymentStatus, updatedAt: timestamp()});
        return {statusCode: 200, body: {received: true, confirmed: false}};
      }
      // Unpaid completion does not regress a terminal payment or restart fulfillment.
      if (!["pending", "checkout_pending"].includes(order.paymentStatus)) return {statusCode: 200, body: {received: true, ignored: true}};
      tx.update(orderRef, {...common, stripeCheckoutStatus: checkoutStatus});
      return {statusCode: 200, body: {received: true, confirmed: false}};
    });
    return result;
  }
  return reconcile;
}
module.exports = {createStripeMerchReconciler};
