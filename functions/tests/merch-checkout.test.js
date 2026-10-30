"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");
const {planInventoryReservation} = require("../src/payments/merch-inventory");
const {normalizeHostedCheckoutMethod, shouldConfirmPaymentFromStripeEvent} =
  require("../src/payments/stripe-checkout");
const {assertProfitConfigurationReady, profitConfigurationIssuesByZone} = require("../src/payments/profit-protection-readiness");
const {estimateFulfillmentShipping} = require("../src/payments/fulfillment-shipping-estimate");

const source = fs.readFileSync(require.resolve("../index.js"), "utf8");
const start = source.indexOf("function fulfillmentShippingCostForZone(");
const end = source.indexOf("const persistOrderWithFinancialSnapshot =", start);
assert.ok(start >= 0 && end > start, "financial calculation source boundaries must exist");
const context = {
  assertProfitConfigurationReady,
  estimateFulfillmentShipping,
  DEFAULT_COMMERCE_SETTINGS: {},
  parsePrice: (value) => Number(value) || 0,
  roundCurrency: (value) => Math.round(Number(value) * 100) / 100,
  HttpsError: class extends Error {
    constructor(code, message, details) { super(message); this.code = code; this.details = details; }
  },
  admin: {firestore: {FieldValue: {serverTimestamp: () => "timestamp"}}},
};
vm.createContext(context);
vm.runInContext(source.slice(start, end), context);

function quote(overrides = {}) {
  const protection = {
    enabled: true, requireCostData: true,
    paymentFeePercent: 3, paymentFeeFixed: 0.3, minimumOrderProfit: 5,
    domesticFulfillmentShippingCost: 5, euFulfillmentShippingCost: 8,
    internationalFulfillmentShippingCost: 15,
  };
  return {
    items: [{productId: "hoodie", unitPrice: 59.5, quantity: 1, unitCost: 20, costCurrency: "EUR"}],
    subtotalAmount: 59.5,
    shippingAmount: 0,
    taxAmount: 9.5,
    totalAmount: 59.5,
    currency: "EUR",
    shippingZone: "DE",
    commerceSettings: {profitProtection: {...protection,
      configurationIssuesByZone: profitConfigurationIssuesByZone(protection)}},
    ...overrides,
  };
}

test("margin deducts VAT, product costs, payment fees and free-shipping costs", () => {
  const result = context.calculateOrderFinancialSnapshot(quote());
  assert.equal(result.netRevenueAfterTax, 50);
  assert.equal(result.paymentFeeEstimateAmount, 2.09);
  assert.equal(result.contributionMarginAmount, 22.91);
});

test("missing or foreign-currency cost data blocks checkout", () => {
  for (const item of [
    {productId: "hoodie", quantity: 1, unitCost: null, costCurrency: "EUR"},
    {productId: "hoodie", quantity: 1, unitCost: 20, costCurrency: "USD"},
  ]) {
    assert.throws(() => context.calculateOrderFinancialSnapshot(quote({items: [item]})),
        (error) => error.code === "failed-precondition");
  }
});

test("missing confirmed fee readiness cannot silently use apparent default values", () => {
  const input = quote();
  delete input.commerceSettings.profitProtection.configurationIssuesByZone;
  assert.throws(() => context.calculateOrderFinancialSnapshot(input),
      (error) => error.details?.reason === "profit_configuration_incomplete");
});

test("multi-piece margin requires and deducts additional supplier shipping", () => {
  const input = quote({
    items: [{productId: "hoodie", unitPrice: 59.5, quantity: 2, unitCost: 20, costCurrency: "EUR"}],
    subtotalAmount: 119, totalAmount: 119, taxAmount: 19,
  });
  assert.throws(() => context.calculateOrderFinancialSnapshot(input),
      (error) => error.details?.reason === "additional_supplier_shipping_missing");
  input.commerceSettings.profitProtection.domesticFulfillmentAdditionalShippingCost = 1.5;
  const result = context.calculateOrderFinancialSnapshot(input);
  assert.equal(result.fulfillmentShippingCostEstimateAmount, 6.5);
  assert.equal(result.contributionMarginAmount, 49.63);
});

test("loss-making purchases and per-piece minimum margins are rejected", () => {
  for (const item of [
    {productId: "hoodie", quantity: 1, unitCost: 55, costCurrency: "EUR"},
    {productId: "hoodie", quantity: 1, unitCost: 20, costCurrency: "EUR", minimumProfitAmount: 30},
  ]) {
    assert.throws(() => context.calculateOrderFinancialSnapshot(quote({items: [item]})),
        (error) => error.code === "failed-precondition");
  }
});

test("PayPal is a hosted method and SOFORT is not offered", () => {
  assert.equal(normalizeHostedCheckoutMethod("paypal"), "PayPal");
  assert.equal(normalizeHostedCheckoutMethod("sofort"), null);
});

test("checkout completion without payment does not confirm payment", () => {
  assert.equal(shouldConfirmPaymentFromStripeEvent("checkout.session.completed", {payment_status: "unpaid"}), false);
  assert.equal(shouldConfirmPaymentFromStripeEvent("checkout.session.completed", {payment_status: "paid"}), true);
});

async function runMerchWebhook({eventType, amount = 5950, currency = "eur", sessionId = "cs_expected", raceConfirmed = false, missing = false, reservationStatus}) {
  let order = {
    paymentStatus: "pending", paymentProvider: "stripe", totalAmount: 59.5,
    currency: "EUR", stripeCheckoutSessionId: "cs_expected", fulfillmentProvider: "manual",
    inventoryReservationStatus: reservationStatus,
    inventoryReservations: [],
  };
  let ledger = {};
  const reference = {get: async () => ({exists: !missing, data: () => order}),
    set: async (updates) => { order = {...order, ...updates}; }};
  const database = {
    doc: () => reference,
    collection: () => ({doc: () => ({ledger: true})}),
    runTransaction: async (callback) => {
      if (raceConfirmed) order.paymentStatus = "confirmed";
      return await callback({
        get: async () => ({exists: true, data: () => order}),
        set: (target, updates) => {
          if (target.ledger) ledger = {...ledger, ...updates};
          else order = {...order, ...updates};
        },
      });
    },
  };
  const firestore = () => database;
  firestore.FieldValue = {serverTimestamp: () => "timestamp", delete: () => null};
  const webhookContext = {
    exports: {}, onRequest: (_config, handler) => handler,
    stripeWebhookSecret: "secret", loadStripeWebhookSecret: () => "secret",
    verifyStripeWebhookSignature: () => {},
    logger: {error() {}, warn() {}, info() {}},
    nonEmptyString: (value) => typeof value === "string" && value.trim() ? value.trim() : null,
    processAiSubscriptionCheckoutWebhook: async () => ({handled: false}),
    processAiSubscriptionLifecycleWebhook: async () => ({handled: false}),
    extractStripeCheckoutIdentifiers: (session) => ({sessionId: session.id, paymentIntentId: "pi_test"}),
    deriveStripeCheckoutStatus: () => "complete", formatStripeShippingAddress: () => ({}),
    shouldConfirmPaymentFromStripeEvent, normalizeHostedCheckoutMethod,
    roundCurrency: context.roundCurrency, admin: {firestore},
  };
  vm.createContext(webhookContext);
  const releaseStart = source.indexOf("async function releaseMerchInventory(");
  const releaseEnd = source.indexOf("function normalizeFulfillmentProvider(", releaseStart);
  vm.runInContext(source.slice(releaseStart, releaseEnd), webhookContext);
  const start = source.indexOf("exports.stripeMerchWebhook = onRequest(");
  const end = source.indexOf("exports.triggerWorkflowAutomation =", start);
  vm.runInContext(source.slice(start, end), webhookContext);
  const response = {statusCode: null, body: null,
    status(code) { this.statusCode = code; return this; },
    json(body) { this.body = body; return this; },
    send(body) { this.body = body; return this; },
  };
  await webhookContext.exports.stripeMerchWebhook({method: "POST", headers: {},
    rawBody: Buffer.from(JSON.stringify({type: eventType, data: {object: {
      id: sessionId, metadata: {orderId: "order1"}, payment_status: "paid",
      amount_total: amount, currency,
    }}})),
  }, response);
  return {order, ledger, response};
}

test("webhook confirms only the stored session with exact amount and currency", async () => {
  const valid = await runMerchWebhook({eventType: "checkout.session.completed"});
  assert.equal(valid.order.paymentStatus, "confirmed");
  assert.equal(valid.ledger.verifiedAmountMinor, 5950);
  for (const overrides of [{amount: 1}, {currency: "usd"}, {sessionId: "cs_other"}]) {
    const invalid = await runMerchWebhook({eventType: "checkout.session.completed", ...overrides});
    assert.notEqual(invalid.order.paymentStatus, "confirmed");
    assert.equal(invalid.ledger.paymentStatus, undefined);
  }
});

test("concurrent confirmation cannot be regressed by failure or amount mismatch", async () => {
  for (const event of [
    {eventType: "checkout.session.expired"},
    {eventType: "checkout.session.async_payment_failed"},
    {eventType: "checkout.session.completed", amount: 1},
  ]) {
    const result = await runMerchWebhook({...event, raceConfirmed: true});
    assert.equal(result.order.paymentStatus, "confirmed");
  }
});

test("unknown order asks Stripe to retry instead of discarding a paid event", async () => {
  const result = await runMerchWebhook({eventType: "checkout.session.completed", missing: true});
  assert.equal(result.response.statusCode, 503);
});

test("inventory reservation aggregates duplicate lines and never changes the input", () => {
  const products = new Map([["piece", {trackInventory: true, stockQuantity: 3}]]);
  const plan = planInventoryReservation([
    {productId: "piece", quantity: 1}, {productId: "piece", quantity: 2},
  ], products);
  assert.equal(plan.updates.get("piece").stockQuantity, 0);
  assert.equal(products.get("piece").stockQuantity, 3);
  assert.throws(() => planInventoryReservation([
    {productId: "piece", quantity: 2}, {productId: "piece", quantity: 2},
  ], products), /Insufficient/);
});

test("variant stock is reserved independently, untracked POD pieces are untouched", () => {
  const products = new Map([
    ["piece", {variants: [{id: "S", stockQuantity: 1}, {id: "L", stockQuantity: 5}]}],
    ["pod", {trackInventory: false}],
  ]);
  const plan = planInventoryReservation([
    {productId: "piece", catalogVariantId: "S", quantity: 1}, {productId: "pod", quantity: 10},
  ], products);
  assert.equal(plan.updates.get("piece").variants[0].stockQuantity, 0);
  assert.equal(plan.updates.get("piece").variants[1].stockQuantity, 5);
  assert.equal(plan.updates.has("pod"), false);
  assert.equal(plan.reservations.length, 1);
});

test("invalid inventory and removed variants fail closed", () => {
  for (const product of [{trackInventory: true}, {trackInventory: true, stockQuantity: -1}]) {
    assert.throws(() => planInventoryReservation([{productId: "piece", quantity: 1}], new Map([["piece", product]])));
  }
  assert.throws(() => planInventoryReservation([{productId: "piece", catalogVariantId: "removed", quantity: 1}],
      new Map([["piece", {variants: []}]])), /Variant missing/);
});

test("expired checkout releases a reservation and late payment requires review", async () => {
  const expired = await runMerchWebhook({eventType: "checkout.session.expired", reservationStatus: "reserved"});
  assert.equal(expired.order.inventoryReservationStatus, "released");
  const late = await runMerchWebhook({eventType: "checkout.session.completed", reservationStatus: "released"});
  assert.equal(late.order.paymentStatus, "inventory_review_required");
  assert.equal(late.response.body.confirmed, false);
  assert.equal(late.response.body.inventoryReviewRequired, true);
  assert.equal(late.ledger.paymentStatus, undefined);
});
