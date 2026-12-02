"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const {gzipSync} = require("node:zlib");
const {createAppleFinanceClient} = require("../src/payments/apple-finance-client");
const {parseAppleFinanceReport} = require("../src/payments/apple-finance-report");
const {createAppleNetImporter} = require("../src/payments/apple-net-import");
const {createAppleNetReportStore} = require("../src/payments/apple-net-report-store");
const {createGoogleNetImporter} = require("../src/payments/google-net-import");
const {normalizeGoogleNetProceeds} = require("../src/payments/google-net-proceeds");
const {createNetImportLedger, netImportReason} = require("../src/payments/store-net-import-ledger");
const {allocationContext} = require("../src/security/paid-ai-allocation");
const {memory} = require("./helpers/ai-funding-fixtures");
const {target, appleRow, appleText, googleFixture, TOKEN, NOW} = require("./helpers/store-net-import-fixtures");
const parse = text => parseAppleFinanceReport({text, target, allowedProductIds: ["com.skydown.ai.creator"]});
test("default-off factories perform no credential, database or provider IO", async () => {
  for (const factory of [createGoogleNetImporter, createAppleNetImporter])
    assert.deepEqual(await factory({})({}), {status: "disabled", credited: false});
});
test("owner-facing diagnoses use fixed categories, never raw provider bodies or credentials", () => {
  assert.equal(netImportReason({status: 403, message: "private-token"}), "net_provider_access_unavailable");
  assert.equal(netImportReason(Error("apple_finance_http_404")), "net_report_unavailable");
  assert.equal(netImportReason(Error("private-key-and-report-body")), "store_net_import_unresolved");
});
test("Google uses reported net, not gross or a guessed fee percentage; repeated fetch time does not refill", async () => {
  const h = googleFixture(), importer = createGoogleNetImporter(h.deps);
  assert.equal((await importer({uid: "A", purchaseToken: TOKEN, requestId: "one"})).status, "credited");
  assert.equal((await importer({uid: "A", purchaseToken: TOKEN, requestId: "two"})).status, "duplicate");
  assert.equal((await importer({uid: "A", purchaseToken: TOKEN, requestId: "two"})).status, "already_admitted");
  const funding = h.db.data.get(`users/A/aiPaidFunding/${allocationContext(h.f).termID}`);
  assert.equal(funding.netEurMicros, 10000000); assert.equal(funding.reservedEurMicros, 0);
  assert.equal(h.calls.order, 2); assert.equal(JSON.stringify([...h.db.data]).includes(TOKEN), false);
});
for (const [name, mutate] of [
  ["missing net", h => { delete h.order.developerRevenueInBuyerCurrency; }],
  ["foreign currency", h => { h.order.developerRevenueInBuyerCurrency.currencyCode = "USD"; }],
  ["net exceeds gross", h => { h.order.developerRevenueInBuyerCurrency.units = "30"; }],
  ["missing provider timestamp", h => { delete h.order.lastEventTime; }],
  ["future provider timestamp", h => { h.order.lastEventTime = new Date(NOW + 1000).toISOString(); }],
  ["provider timestamp before funded period", h => { h.order.lastEventTime = new Date(h.f.period.startEpochSeconds * 1000 - 1).toISOString(); }],
  ["wrong token", h => { h.order.purchaseToken = "different"; }],
  ["wrong customer", h => { h.purchase.externalAccountIdentifiers.obfuscatedExternalAccountId = "a".repeat(64); }],
  ["wrong product", h => { h.order.lineItems[0].productId = "other"; }],
  ["test purchase", h => { h.purchase.testPurchase = {}; }],
]) test(`Google ${name}: review, not credit or zero costs`, async () => {
  const h = googleFixture(); mutate(h);
  const r = await createGoogleNetImporter(h.deps)({uid: "A", purchaseToken: TOKEN, requestId: "bad"});
  assert.equal(r.status, "review_required"); assert.equal([...h.db.data.keys()].some(p => p.includes("/aiPaidFunding/")), false);
});
test("Google refund freezes previously funded balance without inventing net=0", async () => {
  const h = googleFixture(), importer = createGoogleNetImporter(h.deps);
  await importer({uid: "A", purchaseToken: TOKEN, requestId: "paid"});
  h.order.state = "REFUNDED"; delete h.order.developerRevenueInBuyerCurrency; h.order.lastEventTime = new Date(NOW).toISOString();
  assert.equal((await importer({uid: "A", purchaseToken: TOKEN, requestId: "refund"})).status, "frozen");
  const funding = h.db.data.get(`users/A/aiPaidFunding/${allocationContext(h.f).termID}`);
  assert.equal(funding.status, "frozen"); assert.equal(funding.netEurMicros, 10000000);
});
test("Google account deletion and period change during provider IO cannot create/retarget a balance", async () => {
  for (const deleting of [true, false]) {
    const h = googleFixture(), oldFetch = h.deps.fetchOrder;
    h.deps.fetchOrder = async args => { const order = await oldFetch(args);
      if (deleting) h.db.data.delete("users/A");
      else h.db.data.get("users/A/entitlements/ai").paidAiPeriod.endEpochSeconds -= 1;
      return order; };
    assert.equal((await createGoogleNetImporter(h.deps)({uid: "A", purchaseToken: TOKEN, requestId: "race"})).status, "review_required");
    assert.equal([...h.db.data.keys()].some(p => p.includes("/aiPaidFunding/")), false);
  }
});
test("bounded API allowance is shared, conservative and cannot be raised/reset mid-day", async () => {
  const db = memory({}), ledger = createNetImportLedger({db, dailyApiLimit: 2, now: () => NOW});
  await ledger.claim({requestId: "google", provider: "play_store", targetKey: "a", apiCalls: 2});
  await assert.rejects(ledger.claim({requestId: "apple", provider: "app_store", targetKey: "b", apiCalls: 1}), /exhausted_or_invalid/);
  await assert.rejects(createNetImportLedger({db, dailyApiLimit: 4, now: () => NOW}).claim({requestId: "raise", provider: "app_store", targetKey: "b", apiCalls: 1}), /exhausted_or_invalid/);
});
test("Apple real financial shape preserves aggregate net/returns and never invents a customer", () => {
  const r = parse(appleText([appleRow(), appleRow({Quantity: "-1", "Extended Partner Share": "-2.94", "Sale or Return": "R"})]));
  assert.equal(r.reportedNetEurMicros, 2940000); assert.equal(r.rows[0].quantity, 2);
  assert.equal(r.customerAttribution, "unresolved"); assert.equal(r.fundingAllowed, false); assert.equal(r.payoutConfirmed, false);
  assert.equal(JSON.stringify(r).includes("private-fixture-label"), false);
});
test("Apple foreign currency is retained without EUR conversion, valid zero net differs from missing EUR", () => {
  assert.equal(parse(appleText([appleRow({"Partner Share Currency": "USD"})])).reportedNetEurMicros, null);
  assert.equal(parse(appleText([appleRow(), appleRow({Quantity: "-2", "Extended Partner Share": "-5.88", "Sale or Return": "R"})])).reportedNetEurMicros, 0);
});
test("Apple TSV supports BOM, quotes, multiline and tabs without persisting titles", () => {
  const r = parse("\uFEFF" + appleText([appleRow({Title: 'label\twith "quotes"\nand newline'})]));
  assert.equal(r.rows.length, 1); assert.equal(JSON.stringify(r).includes("newline"), false);
});
for (const [name, text] of [
  ["sales-only schema", "Developer Proceeds\tUnits\n2.94\t1\n"],
  ["empty report", appleText([])],
  ["mismatched arithmetic", appleText([appleRow({"Extended Partner Share": "9.99"})])],
  ["comma decimal", appleText([appleRow({"Partner Share": "2,94"})])],
  ["invalid fiscal date", appleText([appleRow({"Start Date": "02/30/2026"})])],
  ["duplicate row", appleText([appleRow(), appleRow()])],
  ["broken quote", '"unterminated'],
]) test(`Apple ${name} is not silently imported as zero or extra income`, () => assert.throws(() => parse(text)));
test("Apple report repeats are idempotent; changed revisions are retained for review, not added to income", async () => {
  const db = memory({}), stage = createAppleNetReportStore({db, now: () => NOW});
  const first = parse(appleText()); assert.equal((await stage(first)).status, "unallocated_requires_review");
  assert.equal((await stage(first)).status, "duplicate_report");
  assert.equal((await stage(parse(appleText([appleRow({Quantity: "1", "Extended Partner Share": "2.94"})])))).status, "changed_requires_review");
  assert.equal(db.data.get(`storeProceedsReports/${first.reportKey}`).reportedNetEurMicros, 5880000);
  assert.equal([...db.data.keys()].filter(p => p.startsWith("storeProceedsReportVersions/")).length, 2);
  assert.equal([...db.data.keys()].some(p => p.includes("aiPaidFunding")), false);
});
test("Apple authenticated client uses fixed GET origin/filters, bounded gzip and sanitized failures", async () => {
  let requests = 0;
  const client = createAppleFinanceClient({getToken: async () => "fake-jwt", fetchImpl: async (url, options) => {
    requests++; const parsed = new URL(url); assert.equal(parsed.origin, "https://api.appstoreconnect.apple.com");
    assert.equal(parsed.pathname, "/v1/financeReports"); assert.equal(parsed.searchParams.get("filter[reportType]"), "FINANCIAL");
    assert.equal(options.method, "GET"); assert.equal(options.redirect, "error"); return new Response(gzipSync(appleText()));
  }});
  assert.equal(await client(target), appleText()); assert.equal(requests, 1);
  await assert.rejects(client({...target, vendorNumber: "https://evil.invalid"}), /target_invalid/); assert.equal(requests, 1);
  const denied = createAppleFinanceClient({getToken: async () => "fake-jwt", fetchImpl: async () => new Response("private provider body fake-jwt", {status: 403})});
  await assert.rejects(denied(target), e => e.message === "apple_finance_http_403");
});
test("Apple excessive decompression and missing report never become an empty valid financial period", async () => {
  const bomb = createAppleFinanceClient({getToken: async () => "jwt", fetchImpl: async () => new Response(gzipSync("x".repeat(5 * 1024 * 1024)))});
  await assert.rejects(bomb(target), /transport_or_encoding_failed/);
  const absent = createAppleFinanceClient({getToken: async () => "jwt", fetchImpl: async () => new Response("", {status: 404})});
  await assert.rejects(absent(target), /http_404/);
});
test("Apple credentials and network exceptions never expose tokens/private keys in errors", async () => {
  const privateError = "private-key-and-jwt-secret";
  const a = createAppleFinanceClient({getToken: async () => { throw Error(privateError); }});
  await assert.rejects(a(target), e => e.message === "apple_finance_credentials_unavailable");
  const b = createAppleFinanceClient({getToken: async () => "jwt", fetchImpl: async () => { throw Error(privateError); }});
  await assert.rejects(b(target), e => e.message === "apple_finance_transport_or_encoding_failed");
});
test("Apple scoped products exclude other apps without claiming their revenue is zero", () => {
  const r = parse(appleText([appleRow({"Vendor Identifier": "unrelated.private.product"})]));
  assert.equal(r.rows.length, 0); assert.equal(r.reportedNetEurMicros, null); assert.equal(r.skippedRowCount, 1);
});
test("Google fractional net money rounds conservatively and uses provider event time, not polling time", () => {
  const h = googleFixture(); h.order.developerRevenueInBuyerCurrency = {currencyCode: "EUR", units: "10", nanos: 123456789};
  const state = {environment: "production", status: "active", productId: h.f.period.productId, purchaseReference: h.f.period.purchaseReference};
  const r = normalizeGoogleNetProceeds({order: h.order, state, period: h.f.period,
    tokenID: h.f.entitlement.playPurchaseTokenHash, now: NOW});
  assert.equal(r.proof.netEurMicros, 10123456); assert.equal(r.proof.observedAtMillis, NOW - 1000);
});
test("Apple end-to-end preparation stages only; it has no funding dependency and does not spend operator pool", async () => {
  const db = memory({}), importer = createAppleNetImporter({enabled: true, db, now: () => NOW, dailyApiLimit: 2,
    allowedProductIds: ["com.skydown.ai.creator"], fetchReport: async () => appleText(), stageReport: createAppleNetReportStore({db, now: () => NOW})});
  assert.equal((await importer({target, requestId: "apple-one"})).status, "unallocated_requires_review");
  assert.equal((await importer({target, requestId: "apple-one"})).status, "already_admitted");
  assert.equal([...db.data.keys()].some(p => /aiPaidFunding|aiTextRouteBudgets/.test(p)), false);
});
