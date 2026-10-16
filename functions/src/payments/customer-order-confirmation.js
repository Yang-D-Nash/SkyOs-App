"use strict";

// Customer copy uses an explicit allowlist. Never pass financial/supplier records here.
function customerOrderConfirmation(orderId, order, supportEmail) {
  if (!/^[A-Za-z0-9_-]{1,120}$/.test(orderId)) throw new Error("invalid_order_id");
  const clean = (value, max = 200) => String(value || "").replace(/[\r\n\u0000-\u001f]/g, " ").slice(0, max).trim();
  const recipient = clean(order.customerEmail || order.userEmail, 254);
  if (!/^[^\s@<>]+@[^\s@<>]+\.[^\s@<>]+$/.test(recipient)) throw new Error("invalid_recipient");
  if (order.paymentStatus !== "confirmed" || order.currency !== "EUR") throw new Error("invalid_payment");
  const minor = (value) => {
    if (typeof value !== "number" || !Number.isFinite(value) || value < 0) throw new Error("invalid_amount");
    const result = Math.round(value * 100);
    if (!Number.isSafeInteger(result)) throw new Error("invalid_amount");
    return result;
  };
  const euro = (cents) => new Intl.NumberFormat("de-DE", {style: "currency", currency: "EUR"}).format(cents / 100);
  if (!Array.isArray(order.items) || !order.items.length || order.items.length > 100) throw new Error("invalid_items");
  let subtotal = 0;
  const lines = order.items.map((item) => {
    if (!Number.isSafeInteger(item.quantity) || item.quantity < 1 || item.quantity > 100) throw new Error("invalid_quantity");
    const amount = minor(item.unitPrice) * item.quantity;
    if (amount <= 0) throw new Error("invalid_price");
    subtotal += amount;
    return `${item.quantity} × ${clean(item.name)} | Farbe: ${clean(item.color) || "–"} | Größe: ${clean(item.size) || "–"} | ${euro(amount)}`;
  });
  const shipping = minor(order.shippingAmount);
  const total = minor(order.totalAmount);
  if (subtotal !== minor(order.subtotalAmount) || subtotal + shipping !== total) throw new Error("amount_mismatch");
  return {
    to: recipient,
    subject: `Skydown – Zahlung erhalten · Bestellung ${orderId}`,
    text: [
      `Hallo ${clean(order.customerName) || ""},`,
      "deine Zahlung wurde bestätigt. Danke für deine Bestellung bei Skydown!",
      `Bestellnummer: ${orderId}`, "", ...lines, "",
      `Artikel: ${euro(subtotal)}`, `Versand: ${euro(shipping)}`,
      `Bezahlt gesamt: ${euro(total)}`, "Alle angezeigten Preise sind Bruttopreise.", "",
      "Wir veranlassen die Produktion nach bestätigter Zahlung. Die Lieferung erfolgt innerhalb von bis zu sechs Wochen nach Zahlungseingang.",
      "Du musst keine weitere Zahlung veranlassen. Bitte bewahre diese Bestellnummer für Rückfragen auf.",
      "Dies ist die Zahlungs- und Bestellbestätigung, keine Rechnung.",
      `Fragen zu deiner Bestellung? ${clean(supportEmail, 254)}`,
    ].join("\n"),
  };
}

function createCustomerConfirmationHandler({firestore, timestamp, send, supportEmail}) {
  return async (event) => {
    const after = event.data?.after?.data();
    if (after?.paymentStatus !== "confirmed" || event.data?.before?.data()?.paymentStatus === "confirmed") return;
    const orderId = event.params.orderId;
    const ref = firestore.collection("orderCustomerNotifications").doc(orderId);
    // Claim before SMTP. Repeated events cannot send a duplicate after an ambiguous result.
    const claimed = await firestore.runTransaction(async (tx) => {
      if ((await tx.get(ref)).exists) return false;
      tx.create(ref, {orderId, status: "preparing", createdAt: timestamp(), updatedAt: timestamp(),
        invoiceStatus: "not_issued"});
      return true;
    });
    if (!claimed) return;
    let mail;
    try { mail = customerOrderConfirmation(orderId, after, supportEmail); }
    catch (_) {
      await ref.update({status: "data_review_required", updatedAt: timestamp()});
      return;
    }
    await ref.update({status: "sending", updatedAt: timestamp()});
    let status = "delivery_unknown";
    try { status = await send(mail) ? "accepted_by_smtp" : "smtp_missing"; }
    catch (_) { /* Acceptance may have happened before a timeout. Do not blindly resend. */ }
    await ref.update({status, updatedAt: timestamp()});
  };
}

module.exports = {customerOrderConfirmation, createCustomerConfirmationHandler};
