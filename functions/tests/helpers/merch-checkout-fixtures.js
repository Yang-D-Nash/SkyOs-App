"use strict";
// Actual handlers/persistence with an explicit fake provider; no Stripe, live Auth or catalog reads.
const {HttpsError} = require("firebase-functions/v2/https");
const {createMerchCheckoutHandlers} = require("../../src/payments/merch-checkout-handlers");
const {createMerchOrderPersistence} = require("../../src/payments/merch-order-persistence");
const policy = require("../../src/payments/merch-checkout-request-policy");
const REQUEST_ID = "11111111-1111-4111-8111-111111111111";
const NOW = 2000000000000;
const PRODUCT = {trackInventory: true, stockQuantity: 10, variants: []};
function request(uid = "A", data = {}) {
  return {app: {appId: "fake-local-app"}, auth: {uid}, data: {
    checkoutRequestID: REQUEST_ID, checkoutRequestProtocolVersion: 2, platform: "ios", paymentMethod: "Stripe",
    totalAmount: 30, items: [{productId: "shirt", quantity: 1}], ...data,
  }};
}
function paths(uid = "A") {
  const key = policy.requestKey(uid, REQUEST_ID, HttpsError);
  return {request: `${policy.COLLECTION}/${key}`, order: `orders/checkout_${key}`,
    financials: `orderFinancials/checkout_${key}`, product: "merchandise/shirt"};
}
function fixture(db, overrides = {}) {
  const state = {now: NOW, enabled: true, secret: "fake-local-key", calls: [], sessions: new Map(), normalizations: 0,
    loseProviderResponse: false};
  const readOrderLifecycle = async (tx, firestore, uid) => {
    const ref = firestore.collection("accountCommerceLifecycle").doc(uid), value = await tx.get(ref);
    if (value.exists && value.data().status !== "active") throw new HttpsError("failed-precondition", "account blocked");
    return ref;
  };
  const recordAccountWriteLifecycle = (tx, ref) => tx.set(ref, {status: "active"});
  const recordOrderLifecycle = (tx, ref, orderId) => tx.set(ref, {status: "active", lastOrderId: orderId});
  const lifecycle = {readOrderLifecycle, recordAccountWriteLifecycle, recordOrderLifecycle, ...overrides.lifecycle};
  const dependencies = {
    firestore: db, HttpsError, ...lifecycle, now: () => state.now,
    assertCallableSecurity: async call => {
      if (!call.app) throw new HttpsError("failed-precondition", "unverified");
    },
    assertAccountWritesAllowed: async uid => {
      if (!uid) throw new HttpsError("unauthenticated", "sign in");
      await db.runTransaction(tx => lifecycle.readOrderLifecycle(tx, db, uid));
    },
    getRuntimeConfig: async () => ({userWritesEnabled: state.enabled}),
    loadPaymentMethodSettings: async () => ({enabled: true}), isHostedPaymentMethodEnabled: value => value.enabled,
    loadStripeSecretKey: () => state.secret, resolveProjectId: () => "demo-skydown-catalog",
    // Normalization itself has a separate test suite. This fixture supplies a trusted server result.
    normalizeOrderSubmissionPayload: async (data, auth) => {
      state.normalizations += 1;
      return {orderData: {orderOwnerUid: auth.uid, paymentStatus: "pending", currency: "EUR", totalAmount: 30,
        shippingAmount: 0, items: structuredClone(data.items)}, financialSnapshot: {privateCost: 12}};
    },
    isZeroCostOrder: () => false, applyZeroCostOrderState: () => { throw Error("unexpected free order"); },
    persistOrderWithFinancialSnapshot: createMerchOrderPersistence({firestore: db, HttpsError, ...lifecycle}),
    createCheckoutSession: async input => {
      state.calls.push(structuredClone(input));
      if (!state.sessions.has(input.idempotencyKey)) state.sessions.set(input.idempotencyKey, {
        sessionId: "cs_local_only", checkoutUrl: "https://checkout.stripe.com/local-only",
        stripeCheckoutStatus: "open", expiresAtEpochSeconds: 2000003600,
      });
      if (state.loseProviderResponse) { state.loseProviderResponse = false; throw Error("simulated lost provider response"); }
      return state.sessions.get(input.idempotencyKey);
    },
  };
  return {db, state, handlers: createMerchCheckoutHandlers(dependencies),
    restart: () => createMerchCheckoutHandlers(dependencies)};
}
module.exports = {fixture, request, paths, PRODUCT, NOW};
