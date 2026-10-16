"use strict";

const SHIPPING_FIELDS = {
  DE: "domesticFulfillmentShippingCost",
  EU: "euFulfillmentShippingCost",
  INTERNATIONAL: "internationalFulfillmentShippingCost",
};

function explicitAmount(raw, key, maximum = Infinity) {
  if (!Object.prototype.hasOwnProperty.call(raw, key)) return false;
  const value = raw[key];
  if (typeof value !== "number" && typeof value !== "string") return false;
  if (typeof value === "string" && !/^\d+(\.\d+)?$/.test(value.trim())) return false;
  const number = Number(value);
  return Number.isFinite(number) && number >= 0 && number <= maximum;
}

// Derive readiness from raw persisted settings, not zero-valued fallbacks.
function profitConfigurationIssuesByZone(raw = {}) {
  const settings = raw && typeof raw === "object" && !Array.isArray(raw) ? raw : {};
  return Object.fromEntries(Object.entries(SHIPPING_FIELDS).map(([zone, shippingField]) => {
    const issues = [];
    if (!explicitAmount(settings, "paymentFeePercent", 100)) issues.push("payment_fee_percent_missing");
    if (!explicitAmount(settings, "paymentFeeFixed")) issues.push("payment_fee_fixed_missing");
    if (!explicitAmount(settings, shippingField)) issues.push("supplier_shipping_missing");
    return [zone, issues];
  }));
}

function assertProfitConfigurationReady(protection, shippingZone, HttpsError) {
  if (protection.enabled !== true) return;
  const zone = shippingZone === "DE" || shippingZone === "EU" ? shippingZone : "INTERNATIONAL";
  const issues = protection.configurationIssuesByZone?.[zone];
  if (!Array.isArray(issues) || issues.length > 0) {
    throw new HttpsError("failed-precondition",
        "Checkout ist voruebergehend gesperrt: Payment-Gebuehren oder Lieferantenversand sind noch nicht ausdruecklich kalkuliert.",
        {reason: "profit_configuration_incomplete"});
  }
}

module.exports = {profitConfigurationIssuesByZone, assertProfitConfigurationReady};
