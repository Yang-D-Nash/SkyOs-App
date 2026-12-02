"use strict";
const {fundingFixture, memory, initial, ports, NOW} = require("./ai-funding-fixtures");
const {googleOrder} = require("./paid-ai-allocation-fixtures");
const {accountHash, tokenHash, PACKAGE} = require("../../src/payments/google-play-contract");
const {createVerifiedFundingRecorder} = require("../../src/security/paid-ai-funding-recorder");
const {createFundingFreeze} = require("../../src/security/paid-ai-funding-freeze");
const TOKEN = "local-only-net-import-token";
const target = {vendorNumber: "12345678", reportType: "FINANCIAL", regionCode: "ZZ", reportDate: "2026-01"};
const headers = ["Start Date", "End Date", "Vendor Identifier", "Quantity", "Partner Share", "Extended Partner Share",
  "Partner Share Currency", "Sale or Return", "Country of Sale", "Product Type Identifier", "Apple Identifier", "Title"];
function appleRow(changes = {}) { return {"Start Date": "01/04/2026", "End Date": "01/31/2026", "Vendor Identifier": "com.skydown.ai.creator",
  Quantity: "2", "Partner Share": "2.94", "Extended Partner Share": "5.88", "Partner Share Currency": "EUR", "Sale or Return": "S",
  "Country of Sale": "DE", "Product Type Identifier": "IAY", "Apple Identifier": "1234567890", Title: "private-fixture-label", ...changes}; }
function appleText(rows = [appleRow()]) {
  const encode = v => /[\t\n\r"]/.test(v) ? '"' + v.replaceAll('"', '""') + '"' : v;
  return headers.join("\t") + "\r\n" + rows.map(r => headers.map(h => encode(r[h])).join("\t")).join("\r\n") + "\r\n";
}
function googleFixture(dbOverride) {
  const f = fundingFixture({provider: "play_store"});
  f.entitlement.playPurchaseTokenHash = tokenHash(PACKAGE, TOKEN);
  const data = initial(f); data["appConfig/paymentMethods"] = {aiSubscriptions: {androidCreatorProductId: f.period.productId}};
  const db = dbOverride || memory(data), p = ports(db);
  const recordFunding = createVerifiedFundingRecorder({db, now: () => NOW, readLifecycle: p.readAccountWriteLifecycle, recordLifecycle: p.recordAccountWriteLifecycle});
  const freezeFunding = createFundingFreeze({db, now: () => NOW, readLifecycle: p.readAccountWriteLifecycle, recordLifecycle: p.recordAccountWriteLifecycle});
  const purchase = {subscriptionState: "SUBSCRIPTION_STATE_ACTIVE", acknowledgementState: "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
    externalAccountIdentifiers: {obfuscatedExternalAccountId: accountHash("A")},
    lineItems: [{productId: f.period.productId, latestSuccessfulOrderId: f.period.purchaseReference, expiryTime: new Date(f.period.endEpochSeconds * 1000).toISOString()}]};
  const order = {...googleOrder(f, TOKEN), lastEventTime: new Date(NOW - 1000).toISOString(),
    developerRevenueInBuyerCurrency: {currencyCode: "EUR", units: "10", nanos: 0}};
  const calls = {purchase: 0, order: 0};
  const deps = {enabled: true, db, now: () => NOW, dailyApiLimit: 20,
    recordFunding, freezeFunding, readLifecycle: p.readAccountWriteLifecycle,
    fetchPurchase: async () => { calls.purchase++; return structuredClone(purchase); },
    fetchOrder: async () => { calls.order++; return structuredClone(order); }};
  return {f, db, data, purchase, order, calls, deps};
}
module.exports = {TOKEN, NOW, target, headers, appleRow, appleText, googleFixture, PACKAGE};
