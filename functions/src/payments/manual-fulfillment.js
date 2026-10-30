"use strict";

// No network or payment operations. All amounts are explicit minor units.
function normalizeManualFulfillment(data) {
  const text = (value, max, required = false) => {
    if (typeof value !== "string" || value.length > max || /[\u0000-\u001f]/.test(value)) throw new Error("Ungueltiges Textfeld.");
    const result = value.trim();
    if (required && !result) throw new Error("Pflichtangabe fehlt.");
    return result;
  };
  const orderId = text(data.orderId, 120, true);
  if (!/^[A-Za-z0-9_-]+$/.test(orderId)) throw new Error("Ungueltige Bestell-ID.");
  if (!Number.isSafeInteger(data.expectedRevision) || data.expectedRevision < 0) throw new Error("Ungueltige Revision.");
  const status = text(data.status, 30, true);
  if (!["preparing", "ordered", "shipped", "completed"].includes(status)) throw new Error("Ungueltiger Bearbeitungsstatus.");
  const supplierReference = text(data.supplierReference, 120);
  const trackingNumber = text(data.trackingNumber, 150);
  const trackingURL = text(data.trackingURL, 1000);
  const shippingCarrier = data.shippingCarrier == null ? null : text(data.shippingCarrier, 30);
  if (shippingCarrier !== null && !["", "dhl", "hermes", "dpd", "gls", "ups", "fedex", "other"].includes(shippingCarrier)) throw new Error("Ungueltiger Versanddienstleister.");
  if (trackingURL) {
    const url = new URL(trackingURL);
    if (url.protocol !== "https:" || url.username || url.password || !url.hostname) throw new Error("Tracking benoetigt eine HTTPS-Adresse ohne Zugangsdaten.");
  }
  if (status !== "preparing" && !supplierReference) throw new Error("PODpartner-Bestellnummer fehlt.");
  if (["shipped", "completed"].includes(status) && !trackingNumber) throw new Error("Sendungsnummer fehlt.");
  const currency = text(data.currency, 3, true).toUpperCase();
  if (!["EUR", "USD", "GBP", "CHF", "CAD", "AUD", "NZD", "SEK", "NOK", "DKK", "PLN", "CZK"].includes(currency)) {
    throw new Error("Diese Kostenwaehrung ist nicht fuer die zweistellige Minor-Unit-Erfassung freigegeben.");
  }
  const costs = {};
  for (const field of ["productionMinor", "shippingMinor", "otherMinor"]) {
    const value = data[field];
    if (value !== null && (!Number.isSafeInteger(value) || value < 0 || value > 100000000)) throw new Error("Kosten muessen bekannte Centbetraege oder null sein.");
    costs[field] = value;
  }
  return {orderId, expectedRevision: data.expectedRevision, status, supplierReference, trackingNumber, trackingURL, shippingCarrier, currency, ...costs};
}

function assertManualTransition(previous, next) {
  const transitions = {
    preparing: ["preparing", "ordered"], ordered: ["ordered", "shipped"],
    shipped: ["shipped", "completed"], completed: ["completed"],
  };
  if (!transitions[previous || "preparing"]?.includes(next)) throw new Error("Bearbeitungsschritte nicht ueberspringen oder zuruecksetzen.");
}

module.exports = {normalizeManualFulfillment, assertManualTransition};
