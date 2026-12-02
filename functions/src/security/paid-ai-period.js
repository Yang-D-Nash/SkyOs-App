"use strict";
const {createHash} = require("node:crypto");
const hash = value => createHash("sha256").update(value).digest("hex");
const positive = n => Number.isSafeInteger(n) && n > 0;
function normalizePaidPeriod(value) {
  if (value?.schemaVersion !== 1 || !["apple_signed_transaction", "google_order"].includes(value.source) ||
      value.provider !== (value.source === "google_order" ? "play_store" : "app_store") ||
      typeof value.productId !== "string" || !value.productId || value.productId.length > 200 ||
      typeof value.purchaseReference !== "string" || !value.purchaseReference || value.purchaseReference.length > 200 ||
      !positive(value.startEpochSeconds) || !positive(value.endEpochSeconds) ||
      value.endEpochSeconds <= value.startEpochSeconds || !positive(value.grossEurMicros) || value.currency !== "EUR") return null;
  return {schemaVersion: 1, source: value.source, provider: value.provider, productId: value.productId,
    purchaseReference: value.purchaseReference, startEpochSeconds: value.startEpochSeconds,
    endEpochSeconds: value.endEpochSeconds, currency: "EUR", grossEurMicros: value.grossEurMicros};
}
// Calendar arithmetic always starts from the original UTC anchor (Jan 31 -> Feb 28 -> Mar 31).
function anniversary(anchorMillis, months) {
  const original = new Date(anchorMillis), target = new Date(anchorMillis);
  target.setUTCDate(1); target.setUTCMonth(original.getUTCMonth() + months);
  const last = new Date(Date.UTC(target.getUTCFullYear(), target.getUTCMonth() + 1, 0)).getUTCDate();
  target.setUTCDate(Math.min(original.getUTCDate(), last));
  return target.getTime();
}
function allocationWindow(anchorEpochSeconds, now) {
  const anchor = anchorEpochSeconds * 1000;
  if (!positive(anchor) || !positive(now) || anchor > now) return null;
  const a = new Date(anchor), n = new Date(now);
  if (!Number.isFinite(a.getTime()) || !Number.isFinite(n.getTime())) return null;
  let index = (n.getUTCFullYear() - a.getUTCFullYear()) * 12 + n.getUTCMonth() - a.getUTCMonth();
  if (anniversary(anchor, index) > now) index--;
  const startMillis = anniversary(anchor, index), endMillis = anniversary(anchor, index + 1);
  if (index < 0 || !positive(startMillis) || !positive(endMillis) || startMillis > now || endMillis <= now) return null;
  return {id: hash(`paid-v2:${anchor}:${index}`), startMillis, endMillis, index};
}
function verifiedPaidPeriod(entitlement, now) {
  const p = normalizePaidPeriod(entitlement?.paidAiPeriod);
  if (!p || entitlement.status !== "active" || !["production", "live"].includes(String(entitlement.environment).toLowerCase()) ||
      entitlement.provider !== p.provider || entitlement.productId !== p.productId || entitlement.purchaseReference !== p.purchaseReference ||
      !positive(entitlement.periodEndEpochSeconds) || !positive(now) || p.startEpochSeconds * 1000 > now ||
      Math.min(p.endEpochSeconds, entitlement.periodEndEpochSeconds) * 1000 <= now) return null;
  return p;
}
module.exports = {normalizePaidPeriod, allocationWindow, verifiedPaidPeriod, hash};
