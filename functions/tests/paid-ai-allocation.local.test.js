"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const {allocationContext, evaluateAllocation} = require("../src/security/paid-ai-allocation");
const {allocationWindow, normalizePaidPeriod} = require("../src/security/paid-ai-period");
const {applePaidPeriod, googlePaidPeriod, prepareGooglePaidPeriod} = require("../src/payments/paid-ai-store-receipt");
const {tokenHash, PACKAGE} = require("../src/payments/google-play-contract");
const {fixture, googleOrder, START, NOW} = require("./helpers/paid-ai-allocation-fixtures");
function evaluate(f = fixture(), extra = {}) {
  return evaluateAllocation({context: allocationContext(f), request: f.request, now: f.now, ...extra});
}
for (const yearly of [false, true]) for (const provider of ["app_store", "play_store"]) {
  test(`${provider} ${yearly ? "annual" : "monthly"}: explicit paid terms reserve one monthly allowance`, () => {
    const f = fixture({yearly, provider}), result = evaluate(f);
    assert.equal(result.allowed, true); assert.equal(result.ledger.reservedEurMicros, 10000);
    assert.equal(result.remainingEurMicros, 990000); assert.equal(result.remainingUnits, 99);
    assert.equal(result.window.startMillis, START); assert.equal(result.window.endMillis, Date.UTC(2026, 1, 28, 12));
  });
}
test("annual purchase cannot consume twelve months upfront", () => {
  const f = fixture({yearly: true}); f.request.estimatedUnitMicros = 1000001;
  assert.equal(evaluate(f).reason, "paid_period_budget_reached");
});
test("UTC anniversary clamps month ends without drifting and restores leap day", () => {
  const anchor = Date.UTC(2024, 0, 31, 18, 14, 9) / 1000;
  for (const [at, expected] of [[Date.UTC(2024, 1, 29, 18, 14, 9), Date.UTC(2024, 2, 31, 18, 14, 9)],
    [Date.UTC(2024, 2, 31, 18, 14, 9), Date.UTC(2024, 3, 30, 18, 14, 9)]]) {
    assert.equal(allocationWindow(anchor, at).startMillis, at); assert.equal(allocationWindow(anchor, at).endMillis, expected);
  }
  const leapAnchor = Date.UTC(2024, 1, 29) / 1000;
  assert.equal(allocationWindow(leapAnchor, Date.UTC(2028, 1, 29)).startMillis, Date.UTC(2028, 1, 29));
  assert.equal(allocationWindow(anchor, anchor * 1000 - 1), null);
});
test("annual term has twelve contiguous anchored windows, no rollover or advance borrowing", () => {
  const f = fixture({yearly: true}); let next = START, termLedger;
  for (let i = 0; i < 12; i++) {
    const context = allocationContext({...f, now: next});
    assert.equal(context.allowed, true); assert.equal(context.window.startMillis, next);
    const r = evaluateAllocation({context, request: {...f.request, estimatedUnitMicros: 1000000, requestId: `month-${i}`}, now: next, termLedger});
    assert.equal(r.allowed, true); termLedger = r.termLedger; next = context.window.endMillis;
  }
  assert.equal(next, f.period.endEpochSeconds * 1000); assert.equal(termLedger.reservedEurMicros, 12000000);
  assert.equal(allocationContext({...f, now: next}).reason, "paid_period_unverified");
});
test("annual total cap remains binding even when a shifted account anchor touches thirteen months", () => {
  const f = fixture({yearly: true}), anchor = {schemaVersion: 2, currency: "EUR", anchorEpochSeconds: Date.UTC(2025, 0, 1) / 1000};
  let termLedger, next = START;
  for (let i = 0; i < 12; i++) {
    const context = allocationContext({...f, anchor, now: next});
    const r = evaluateAllocation({context, request: {...f.request, estimatedUnitMicros: 1000000}, now: next, termLedger});
    assert.equal(r.allowed, true); termLedger = r.termLedger; next = context.window.endMillis;
  }
  assert.equal(evaluateAllocation({context: allocationContext({...f, anchor, now: next}), request: f.request, now: next, termLedger}).reason, "paid_period_budget_reached");
});
test("provider, product, plan and renewal changes share account monthly spend, not a new empty budget", () => {
  const f = fixture({yearly: true}), context = allocationContext(f), first = evaluate(f);
  const g = fixture({provider: "play_store", yearly: true, plan: "studio", reference: "other-order"});
  const changed = allocationContext({...g, anchor: context.anchor});
  assert.equal(changed.window.id, first.window.id);
  const result = evaluateAllocation({context: changed, monthly: first.ledger, request: {...g.request, estimatedUnitMicros: 1000000}, now: NOW});
  assert.equal(result.reason, "paid_period_budget_reached");
});
test("changing policy or even same revision amounts cannot rewrite an already pinned term", () => {
  const f = fixture({yearly: true}), context = allocationContext(f);
  for (const change of [p => { p.revision = "new_3"; }, p => { p.plans.creator.budgetEurMicros += 1; }]) {
    const p = structuredClone(f.policy); change(p);
    assert.equal(evaluate({...f, policy: p}, {priorTerms: context.terms}).reason, "paid_terms_migration_required");
  }
  const reversed = Object.fromEntries(Object.entries(context.terms).reverse());
  assert.equal(evaluate(f, {priorTerms: reversed}).allowed, true);
});
for (const [name, change, reason] of [
  ["missing proof", f => { delete f.entitlement.paidAiPeriod; }, "paid_period_unverified"],
  ["trial currency", f => { f.entitlement.paidAiPeriod.currency = "USD"; }, "paid_period_unverified"],
  ["sandbox", f => { f.entitlement.environment = "sandbox"; }, "paid_period_unverified"],
  ["revocation", f => { f.entitlement.status = "canceled"; }, "paid_period_unverified"],
  ["different order", f => { f.entitlement.purchaseReference = "other"; }, "paid_period_unverified"],
  ["entitlement expired before funded end", f => { f.entitlement.periodEndEpochSeconds = NOW / 1000; }, "paid_period_unverified"],
  ["unreviewed economics", f => { f.policy.plans.creator.products[0].economicsReviewed = false; }, "paid_terms_unpriced"],
  ["unknown revenue", f => { delete f.policy.plans.creator.products[0].netRevenueFloorEurMicros; }, "paid_terms_unpriced"],
  ["insufficient gross", f => { f.entitlement.paidAiPeriod.grossEurMicros = 1; }, "paid_terms_unpriced"],
  ["loss-making term", f => { f.policy.plans.creator.products[0].operatingReserveEurMicros = 99999999; }, "paid_terms_unpriced"],
  ["ambiguous products", f => { f.policy.plans.creator.products.push(f.policy.plans.creator.products[0]); }, "paid_terms_unpriced"],
  ["annual term mislabeled monthly", f => { f.policy.plans.creator.products[0].billingPeriod = "monthly"; }, "paid_terms_unpriced"],
]) test(`${name} fails closed`, () => { const f = fixture({yearly: true}); change(f); assert.equal(allocationContext(f).reason, reason); });
test("durable request identity, quotas, unpriced routes and corrupt ledgers cannot bypass limits", () => {
  const f = fixture(), first = evaluate(f);
  assert.equal(evaluate(f, {priorRequest: first.reservation}).reason, "paid_request_already_reserved");
  assert.equal(evaluate({...f, request: {...f.request, kind: "agent"}}).reason, "paid_route_not_priced");
  assert.equal(evaluate(f, {monthly: {...first.ledger, reservedEurMicros: "0"}}).reason, "paid_ledger_invalid");
  assert.equal(evaluate(f, {termLedger: {...first.termLedger, windowId: "other"}}).reason, "paid_ledger_invalid");
  assert.equal(evaluate({...f, request: {...f.request, expectedPlan: "studio"}}).reason, "paid_entitlement_changed");
  assert.equal(evaluate({...f, request: {...f.request, estimateCurrency: "USD"}}).reason, "paid_estimate_unverified");
  assert.equal(evaluate({...f, request: {...f.request, estimatedUnitMicros: Number.MAX_SAFE_INTEGER, weight: 100}}).reason, "paid_estimate_unverified");
  f.policy.plans.creator.quotas.text = 0;
  f.policy.plans.creator.products[0].termQuotas.text = 0;
  assert.equal(evaluate(f).reason, "paid_period_quota_reached");
});
test("bad anchor and unknown calendar dates never create a new allowance", () => {
  for (const anchor of [{}, {schemaVersion: 2, currency: "EUR", anchorEpochSeconds: 0}, {schemaVersion: 2, currency: "USD", anchorEpochSeconds: START / 1000}])
    assert.equal(allocationContext({...fixture(), anchor}).reason, "paid_anchor_invalid");
  assert.equal(normalizePaidPeriod({...fixture().period, grossEurMicros: Infinity}), null);
});
test("Apple proof uses current signed purchase, positive EUR base price, not original start or promotional offers", () => {
  const f = fixture({yearly: true}), tx = {environment: "Production", payload: {productId: f.entitlement.productId,
    transactionId: "signed-local", originalPurchaseDate: 1, purchaseDate: START, expiresDate: f.period.endEpochSeconds * 1000, price: 200000, currency: "EUR"}};
  assert.equal(applePaidPeriod(tx).startEpochSeconds, START / 1000);
  for (const change of [{price: 0}, {currency: "USD"}, {offerType: 1}, {revocationDate: NOW}, {isUpgraded: true}, {purchaseDate: undefined}])
    assert.equal(applePaidPeriod({...tx, payload: {...tx.payload, ...change}}), null);
});
test("Google accounting proof must match live subscription order/token/product and funded base phase", () => {
  const f = fixture({provider: "play_store", yearly: true}), order = googleOrder(f, "fake-token"), state = {...f.entitlement};
  const args = {state, order, tokenID: tokenHash(PACKAGE, "fake-token")};
  assert.equal(googlePaidPeriod(args).startEpochSeconds, START / 1000);
  for (const change of [{state: "PENDING"}, {state: "REFUNDED"}, {purchaseToken: "other"}, {orderId: "other"},
    {total: {currencyCode: "USD", units: "200"}}, {lineItems: []}]) assert.throws(() => googlePaidPeriod({...args, order: {...order, ...change}}));
  order.lineItems[0].subscriptionDetails.offerPhaseDetails = {freeTrialDetails: {}};
  assert.throws(() => googlePaidPeriod({...args, order}));
});
test("disabled/schema-1 cost policy performs no Google order calls", async () => {
  for (const data of [undefined, {enabled: false, schemaVersion: 2}, {enabled: true, schemaVersion: 1}]) {
    let calls = 0;
    assert.equal(await prepareGooglePaidPeriod({paidPolicyEnabled: true, db: {doc: () => ({get: async () => ({data: () => data})})},
      fetchOrder: async () => { calls++; }, state: {status: "active", environment: "production"}}), null);
    assert.equal(calls, 0);
  }
});
test("disabled global rollout performs neither cost-policy lookup nor Google order request", async () => {
  assert.equal(await prepareGooglePaidPeriod({db: null, fetchOrder: () => { throw Error("must not execute"); },
    state: {status: "active", environment: "production"}}), null);
});
test("actual authorization composition applies paid budgets only to paid nonstaff plans under explicit opt-in", () => {
  const fs = require("node:fs"), path = require("node:path");
  const source = fs.readFileSync(path.resolve(__dirname, "../index.js"), "utf8");
  assert.ok(source.includes('paidPolicyEnabled:process.env.AI_PAID_POLICY_V1_ENABLED === "true"'));
  assert.ok(source.includes('fundingEnabled:process.env.AI_REVENUE_FUNDING_ENABLED === "true"'));
  const {selectFundingPool} = require('../src/security/ai-funding-admission');
  for (const plan of [null, "free", "creator", "studio"]) for (const role of ["owner", "admin", "user", "subadmin"]) for (const enabled of [false, true])
    assert.equal(selectFundingPool({enabled, role, plan}), !enabled ? "legacy" :
      ["user", "subadmin"].includes(role) && ["creator", "studio"].includes(plan) ? "paid" : "operator");
});
