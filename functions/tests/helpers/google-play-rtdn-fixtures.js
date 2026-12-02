"use strict";
const {PACKAGE, accountHash, tokenHash} = require("../../src/payments/google-play-contract");
const {settings, dependencies} = require("./subscription-purchase-fixtures");
const NOW = Date.UTC(2026, 10, 6, 12), TOKEN = "local-private-purchase-token-A";
const config = {projectID: "demo-skydown-catalog", topic: "play-rtdn-local", dailyApiLimit: 60};
function event(id = "message-1", change = {}) {
  const value = {version: "1.0", packageName: PACKAGE, eventTimeMillis: String(NOW),
    subscriptionNotification: {version: "1.0", notificationType: 4, purchaseToken: TOKEN}, ...change};
  return {source: `//pubsub.googleapis.com/projects/${config.projectID}/topics/${config.topic}`,
    type: "google.cloud.pubsub.topic.v1.messagePublished", data: {message: {messageId: id, data: Buffer.from(JSON.stringify(value)).toString("base64")}}};
}
function purchase(change = {}) { return {subscriptionState: "SUBSCRIPTION_STATE_ACTIVE", acknowledgementState: "ACKNOWLEDGEMENT_STATE_PENDING",
  externalAccountIdentifiers: {obfuscatedExternalAccountId: accountHash("A")}, startTime: new Date(NOW - 1000).toISOString(),
  lineItems: [{productId: "play.creator.month", expiryTime: new Date(NOW + 30 * 86400000).toISOString(), latestSuccessfulOrderId: "GPA.local-only.1"}], ...change}; }
function initial() { return {"users/A": {role: "user", aiAccessEnabled: true, quotaPlan: "free"}, "appConfig/paymentMethods": structuredClone(settings),
  [`playSubscriptionAccounts/${accountHash("A")}`]: {uid: "A", schemaVersion: 1},
  "aiSubscriptionPurchaseGates/A": {requestID: "11111111-1111-4111-8111-111111111111", provider: "play_store", status: "reserved", plan: "creator", period: "monthly", productID: "play.creator.month"}}; }
function deps(db) {
  const calls = {fetch: 0, ack: 0}; let value = purchase(); let clock = NOW;
  const result = {...dependencies(db), now: () => clock, deleteField: () => null,
    canonicalPayload: (state, metadata) => ({...state, ...metadata, schemaVersion: 2}),
    limitsForPlan: plan => ({quotaPlan: plan}), limitsForRole: () => ({quotaPlan: "free"}), capabilities: ({status}) => ({premiumOutputs: status === "active"}),
    fetchPurchase: async () => { calls.fetch++; return structuredClone(value); },
    acknowledge: async () => { calls.ack++; value.acknowledgementState = "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED"; }};
  return {deps: result, calls, setPurchase: next => { value = next; }, setTime: next => { clock = next; }};
}
module.exports = {NOW, TOKEN, config, event, purchase, initial, deps, accountHash, tokenHash, PACKAGE};
