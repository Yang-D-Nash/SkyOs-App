"use strict";
const fs = require("node:fs"), vm = require("node:vm");
const {memoryFirestore} = require("./chat-memory-firestore");
const {createStripeMerchReconciler} = require("../../src/payments/stripe-merch-reconciler");
const {createStripeWebhookHandler} = require("../../src/payments/stripe-webhook-handler");
function order(change = {}) { return {orderOwnerUid: "A", paymentStatus: "pending", paymentProvider: "stripe", totalAmount: 59.5,
  currency: "EUR", stripeCheckoutSessionId: "cs_expected", paymentMethod: "Stripe", fulfillmentProvider: "manual",
  inventoryReservationStatus: "reserved", inventoryReservations: [], ...change}; }
function event(type = "checkout.session.completed", change = {}) { return {id: "evt_local_only", type, data: {object: {
  id: "cs_expected", object: "checkout.session", mode: "payment", status: "complete", metadata: {orderId: "order1"}, payment_status: "paid",
  payment_intent: "pi_test", amount_total: 5950, currency: "eur", ...change}}}; }
function releaseFor(db) {
  const source = fs.readFileSync(require.resolve("../../index.js"), "utf8");
  const start = source.indexOf("async function releaseMerchInventory("), end = source.indexOf("function normalizeFulfillmentProvider(", start);
  const context = {admin: {firestore: () => db}}; vm.createContext(context);
  vm.runInContext(source.slice(start, end), context);
  return context.releaseMerchInventory;
}
function reconciler(db) { return createStripeMerchReconciler({db, timestamp: () => 42, deleteField: () => null, releaseInventory: releaseFor(db)}); }
async function runMerchWebhook({eventType, amount = 5950, currency = "eur", sessionId = "cs_expected",
  raceConfirmed = false, missing = false, reservationStatus, changeBeforeTransaction, eventChange = {}, orderChange = {}}) {
  const initial = {"orderFinancials/order1": {orderOwnerUid: "A", paymentStatus: "pending", privateCost: 20}};
  if (!missing) initial["orders/order1"] = order({...orderChange,
    ...(reservationStatus ? {inventoryReservationStatus: reservationStatus} : {})});
  const db = memoryFirestore(initial), transaction = db.runTransaction;
  db.runTransaction = async callback => {
    if (raceConfirmed) db.data.get("orders/order1").paymentStatus = "confirmed";
    if (changeBeforeTransaction) changeBeforeTransaction(db.data);
    return transaction(callback);
  };
  const firestore = () => db; firestore.FieldValue = {serverTimestamp: () => 42, delete: () => null};
  const context = {exports: {}, onRequest: (_options, handler) => handler, stripeWebhookSecret: "fake-secret",
    loadStripeWebhookSecret: () => "fake-secret", verifyStripeWebhookSignature: () => {}, admin: {firestore},
    processAiSubscriptionCheckoutWebhook: async () => ({handled: false}), processAiSubscriptionLifecycleWebhook: async () => ({handled: false}),
    createStripeMerchReconciler, createStripeWebhookHandler, releaseMerchInventory: releaseFor(db), logger: {error() {}}};
  const source = fs.readFileSync(require.resolve("../../index.js"), "utf8"), start = source.indexOf("exports.stripeMerchWebhook = onRequest("),
    end = source.indexOf("exports.triggerWorkflowAutomation =", start);
  vm.runInNewContext(source.slice(start, end), context);
  const response = {statusCode: null, body: null, status(code) { this.statusCode = code; return this; },
    json(body) { this.body = body; return this; }, send(body) { this.body = body; return this; }};
  await context.exports.stripeMerchWebhook({method: "POST", headers: {}, rawBody: Buffer.from(JSON.stringify(
    event(eventType, {amount_total: amount, currency, id: sessionId, ...eventChange})))}, response);
  return {order: db.data.get("orders/order1"), ledger: db.data.get("orderFinancials/order1"), response, db};
}
module.exports = {order, event, releaseFor, reconciler, runMerchWebhook};
