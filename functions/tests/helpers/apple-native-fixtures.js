"use strict";
const {createAppleNativeStore} = require("../../src/payments/apple-native-store");
const {appleCurrentProof} = require("../../src/payments/apple-current-proof");
const {settings, dependencies} = require("./subscription-purchase-fixtures");
const NOW = Date.UTC(2026, 10, 6, 12);
function initial() { return {"users/A": {role: "user", aiAccessEnabled: true, quotaPlan: "free"},
  "appConfig/paymentMethods": structuredClone(settings), "aiSubscriptionPurchaseGates/A": {
    requestID: "11111111-1111-4111-8111-111111111111", status: "reserved", provider: "app_store", productID: "ios.creator.month"}}; }
function receipt(change = {}) { const state = {status: "active", provider: "app_store", sourcePlatform: "ios", plan: "creator",
  productId: "ios.creator.month", transactionId: "local-transaction-1", originalTransactionId: "local-original-1", environment: "Production",
  signedAtEpochMillis: NOW-500, currentPeriodStartEpochSeconds: NOW/1000-1000,
  currentPeriodEndEpochSeconds: NOW/1000+86400, paidAiPeriod: null, ...change};
  if (!Object.hasOwn(change, "currentStatusProof")) state.currentStatusProof = appleCurrentProof(state,
    {accountID: "A", statusCode: {active: 1, expired: 2, past_due: 3, canceled: 5}[state.status], requestedAt: NOW-500, checkedAt: NOW,
      renewalSignedAt: state.signedAtEpochMillis, paidPeriodEnd: state.currentPeriodEndEpochSeconds});
  return state;
}
function deps(db) { return {...dependencies(db), now: () => NOW, deleteField: () => null,
  canonicalPayload: (state, metadata) => ({...state, ...metadata, schemaVersion: 2}),
  limitsForPlan: plan => ({quotaPlan: plan, aiTextRequestsPerDay: 20}), limitsForRole: () => ({quotaPlan: "free", aiTextRequestsPerDay: 1}),
  capabilities: ({status}) => ({premiumOutputs: status === "active"})}; }
function fixture(db, overrides = {}) { const ports = {...deps(db), ...overrides}; return {db, ports, store: createAppleNativeStore(ports)}; }
module.exports = {initial, receipt, deps, fixture, NOW};
