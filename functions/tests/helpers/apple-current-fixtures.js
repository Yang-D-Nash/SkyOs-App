"use strict";
const {NOW} = require("./apple-native-fixtures");
const {createDeterministicAppAccountToken} = require("../../src/payments/app-store-subscriptions");
const {createAppleCurrentStatusSync} = require("../../src/payments/apple-current-status-sync");
const BUNDLE = "local.fake.bundle", APP_ID = 123, GROUP = "local-ai-group";
function transaction(change = {}) { return {bundleId: BUNDLE, environment: "Production", type: "Auto-Renewable Subscription",
  productId: "ios.creator.month", transactionId: "local-transaction-1", originalTransactionId: "local-original-1",
  appAccountToken: createDeterministicAppAccountToken("A"), subscriptionGroupIdentifier: GROUP, quantity: 1,
  purchaseDate: NOW-1000, expiresDate: NOW+86400000, signedDate: NOW-500, currency: "EUR", price: 9990, ...change}; }
function renewal(change = {}) { return {environment: "Production", originalTransactionId: "local-original-1",
  productId: "ios.creator.month", appAccountToken: createDeterministicAppAccountToken("A"),
  autoRenewStatus: 1, signedDate: NOW-400, isInBillingRetryPeriod: false, ...change}; }
function response(status = 1) { return {environment: "Production", bundleId: BUNDLE, appAppleId: APP_ID,
  data: [{subscriptionGroupIdentifier: GROUP, lastTransactions: [{originalTransactionId: "local-original-1", status,
    signedTransactionInfo: "fake-transaction-jws", signedRenewalInfo: "fake-renewal-jws"}]}]}; }
function request(change = {}) {return {uid: "A", decodedTransactions: [{environment: "Production", payload: transaction()}],
  productIdToPlan: {"ios.creator.month": "creator", "ios.studio.month": "studio"}, bundleId: BUNDLE, appAppleId: APP_ID, ...change};}
function fixture({body = response(), t = transaction(), r = renewal(), readStatus, verifyPayload,
  now = () => NOW, timeoutMillis = 12000, allowSandbox = false} = {}) {
  const calls = {read: [], verify: []};
  const sync = createAppleCurrentStatusSync({now, timeoutMillis, allowSandbox, appAccountToken: createDeterministicAppAccountToken,
    readStatus: readStatus || (async args => {calls.read.push(args); return structuredClone(body);}),
    verifyPayload: verifyPayload || (async args => {calls.verify.push(args); return structuredClone(args.kind === "transaction" ? t : r);})});
  return {sync, calls};
}
module.exports = {fixture, transaction, renewal, response, request, NOW, BUNDLE, APP_ID, GROUP};
