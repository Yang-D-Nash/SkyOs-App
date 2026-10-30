"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const {normalizeManualFulfillment: normalize, assertManualTransition: transition} = require("../src/payments/manual-fulfillment");
const base = () => ({orderId: "order1", expectedRevision: 0, status: "preparing", supplierReference: "",
  trackingNumber: "", trackingURL: "", currency: "EUR", productionMinor: null, shippingMinor: null, otherMinor: null});
test("carrier is optional for old clients, explicit selection is allowlisted", () => {
  assert.equal(normalize(base()).shippingCarrier, null);
  assert.equal(normalize({...base(), shippingCarrier: "dhl"}).shippingCarrier, "dhl");
  assert.throws(() => normalize({...base(), shippingCarrier: "arbitrary-link"}));
});
test("shipment requires tracking and actual supplier order reference", () => {
  assert.throws(() => normalize({...base(), status: "shipped"}));
  assert.throws(() => normalize({...base(), status: "shipped", supplierReference: "POD-1"}));
  assert.equal(normalize({...base(), status: "shipped", supplierReference: "POD-1", trackingNumber: "123", shippingCarrier: "dhl"}).status, "shipped");
});
test("only current and next stage are allowed, not regressions or jumps", () => {
  for (const [before, after] of [["preparing", "ordered"], ["ordered", "shipped"], ["shipped", "completed"], ["completed", "completed"]]) transition(before, after);
  for (const [before, after] of [["preparing", "shipped"], ["shipped", "ordered"], ["completed", "preparing"]]) assert.throws(() => transition(before, after));
});
test("tracking links cannot contain credentials or non-HTTPS schemes", () => {
  assert.throws(() => normalize({...base(), trackingURL: "javascript:alert(1)"}));
  assert.throws(() => normalize({...base(), trackingURL: "https://user:pass@example.invalid"}));
  assert.equal(normalize({...base(), trackingURL: "https://example.invalid/track"}).trackingURL, "https://example.invalid/track");
});
