"use strict";

const crypto = require("node:crypto");
const RETRY_WINDOW_MS = 20 * 60 * 60 * 1000; // Deliberately below Stripe's minimum 24 h retention.
const COLLECTION = "merchCheckoutRequests";
const PROVIDER_VERSION = 1; // Bump when provider parameter construction changes; old unknown attempts must stop.
const REQUEST_PROTOCOL_VERSION = 2; // Distinct callable; never infer this contract from an older start endpoint.
const CLOSED_STATE = "closed_without_order";
const CLOSURE_VERSION = 1;

function hash(value) { return crypto.createHash("sha256").update(value).digest("hex"); }

function requestKey(uid, value, HttpsError) {
  if (typeof value !== "string" || !/^[a-f0-9]{8}-[a-f0-9]{4}-4[a-f0-9]{3}-[89ab][a-f0-9]{3}-[a-f0-9]{12}$/i.test(value)) {
    throw new HttpsError("invalid-argument", "Checkout-Anfrage-ID fehlt oder ist ungültig.");
  }
  return hash(JSON.stringify([uid, value.toLowerCase()]));
}

function stable(value) {
  if (Array.isArray(value)) return value.map(stable);
  if (value && typeof value === "object") {
    return Object.fromEntries(Object.keys(value).sort().map((key) => [key, stable(value[key])]));
  }
  return value ?? null;
}

function fingerprint(data, HttpsError) {
  const keys = ["userEmail", "customerName", "customerEmail", "whatsApp", "shippingAddress",
    "shippingAddressData", "shippingZone", "shippingCountryCode", "paymentMethod", "subtotalAmount",
    "shippingAmount", "taxRate", "taxAmount", "totalAmount", "fulfillmentProvider", "message", "items", "platform"];
  const encoded = JSON.stringify(stable(Object.fromEntries(keys.map((key) => [key, data[key] ?? null]))));
  if (encoded.length > 256000) throw new HttpsError("invalid-argument", "Checkout-Anfrage zu groß.");
  return hash(encoded);
}

function providerInput({projectId, orderId, orderData, paymentMethod, platform}) {
  const keys = ["items", "currency", "shippingAmount", "shippingZone", "shippingCountryCode",
    "customerEmail", "userEmail", "fulfillmentProvider"];
  return {projectId, orderId, paymentMethod, platform,
    orderData: Object.fromEntries(keys.map((key) => [key, orderData[key] ?? null]))};
}

function closureReceipt(data, uid, requestID, HttpsError) {
  if (data?.state !== CLOSED_STATE) return null;
  if (data.ownerUID !== uid || data.closureVersion !== CLOSURE_VERSION || data.requestProtocolVersion !== REQUEST_PROTOCOL_VERSION) {
    throw new HttpsError("failed-precondition", "Anfrageabschluss benötigt Prüfung.");
  }
  return {found: true, state: CLOSED_STATE, closureVersion: CLOSURE_VERSION,
    checkoutRequestID: requestID.toLowerCase(), checkoutRequestProtocolVersion: REQUEST_PROTOCOL_VERSION};
}

module.exports = {COLLECTION, PROVIDER_VERSION, REQUEST_PROTOCOL_VERSION, CLOSED_STATE, CLOSURE_VERSION,
  RETRY_WINDOW_MS, hash, requestKey, fingerprint, providerInput, closureReceipt};
