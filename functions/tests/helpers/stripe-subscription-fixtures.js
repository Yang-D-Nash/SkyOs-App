"use strict";
const {createSubscriptionEventReconciler} = require("../../src/payments/subscription-account-review");
const {settings} = require("./subscription-purchase-fixtures");
const {deps, NOW} = require("./apple-native-fixtures");
const REQUEST = "11111111-1111-4111-8111-111111111111";
function initial() { return {"users/A": {role: "user", aiAccessEnabled: true, quotaPlan: "free"},
  "appConfig/paymentMethods": settings, "aiSubscriptionPurchaseGates/A": {
    status: "reserved", provider: "stripe", productID: "price_creator", requestID: REQUEST,
    checkout: {sessionId: "cs_local"}}}; }
function input({type = "checkout.session.completed", paid = true, id = "evt_local_1", created = NOW/1000-10} = {}) {
  const object = type.startsWith("customer.subscription.") ? {id: "sub_local", object: "subscription", status: type.endsWith("deleted") ? "canceled" : "active",
    customer: "cus_local", current_period_start: NOW/1000-100, current_period_end: NOW/1000+86400,
    items: {data: [{price: {id: "price_creator"}}]}} : {id: "cs_local", mode: "subscription", payment_status: paid ? "paid" : "unpaid",
    subscription: "sub_local", customer: "cus_local", metadata: {priceId: "price_creator", purchaseRequestID: REQUEST}};
  return {uid: "A", expectedUid: "A", event: {id, type, created, livemode: true}, object, updates: {
    aiSubscriptionStatus: type.endsWith("deleted") ? "canceled" : "active", aiSubscriptionPlan: "creator", aiSubscriptionPriceId: "price_creator",
    aiSubscriptionStripeCustomerId: "cus_local", aiSubscriptionStripeSubscriptionId: "sub_local", aiSubscriptionStripeCheckoutSessionId: "cs_local"}};
}
function fixture(db, overrides = {}) {
  const ports = {...deps(db), ...overrides};
  return {db, ports, apply: createSubscriptionEventReconciler(ports)};
}
module.exports = {initial, input, fixture, NOW};
