"use strict";

const ADDITIONAL_FIELDS = {
  DE: "domesticFulfillmentAdditionalShippingCost",
  EU: "euFulfillmentAdditionalShippingCost",
  INTERNATIONAL: "internationalFulfillmentAdditionalShippingCost",
};

function toMinor(value) {
  if (typeof value !== "number" && typeof value !== "string") return null;
  const text = String(value).trim();
  if (!/^\d{1,6}(\.\d{1,2})?$/.test(text)) return null;
  const [whole, fraction = ""] = text.split(".");
  return Number(whole) * 100 + Number(fraction.padEnd(2, "0"));
}

// A configured upper-bound estimate, not a live supplier quote. Operators must
// cover the most expensive supported product/mixed-cart shipping combination.
function estimateFulfillmentShipping({items, firstShippingCost, protection, shippingZone}, HttpsError) {
  const quantity = Array.isArray(items) ? items.reduce((sum, item) => {
    if (!Number.isSafeInteger(item.quantity) || item.quantity < 1) return NaN;
    return sum + item.quantity;
  }, 0) : 0;
  if (!Number.isSafeInteger(quantity) || quantity < 1) {
    throw new HttpsError("invalid-argument", "Ungueltige Versandmenge.");
  }
  if (quantity === 1) return firstShippingCost;
  const zone = shippingZone === "DE" || shippingZone === "EU" ? shippingZone : "INTERNATIONAL";
  const additionalMinor = toMinor(protection[ADDITIONAL_FIELDS[zone]]);
  if (additionalMinor === null) {
    if (protection.enabled !== true) return firstShippingCost;
    throw new HttpsError("failed-precondition",
        "Checkout ist voruebergehend gesperrt: POD-Versand fuer weitere Pieces ist noch nicht kalkuliert.",
        {reason: "additional_supplier_shipping_missing"});
  }
  const firstMinor = toMinor(firstShippingCost);
  const totalMinor = firstMinor === null ? NaN : firstMinor + additionalMinor * (quantity - 1);
  if (!Number.isSafeInteger(totalMinor)) {
    throw new HttpsError("failed-precondition", "Die Lieferantenversandkalkulation ist ungueltig.");
  }
  return totalMinor / 100;
}

module.exports = {estimateFulfillmentShipping};
