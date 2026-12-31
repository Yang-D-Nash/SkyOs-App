"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const {fundingFixture, initial, memory, NOW, ports} = require("../tests/helpers/ai-funding-fixtures");
const {createVerifiedFundingRecorder} = require("../src/security/paid-ai-funding-recorder");
const {hash} = require("../src/security/paid-ai-period");
const {godaiPlan} = require("../src/security/godai-plan");
const {chooseRoute} = require("../src/ai/godai-policy");
const {createGodaiGateway} = require("../src/ai/godai-gateway");
const {prepareGodaiAdmission} = require("../src/ai/godai-admission");

const env = {GODAI_TEXT_MODE: "production", GODAI_PROVIDER_SPEND_APPROVED: "true",
  AI_REVENUE_FUNDING_ENABLED: "true", AI_PAID_POLICY_V1_ENABLED: "true",
  AI_GATEWAY_BASE_URL: "https://paid.invalid/v1", ALLOW_PAID_AI_FALLBACK: "true"};
const digest = "f".repeat(64);
function harness(provider = "play_store", yearly = false) {
  const f = fundingFixture({provider, yearly});
  Object.assign(f.entitlement, {version: 1, schemaVersion: 2}, provider === "app_store" ?
    {source: "ios", originEventId: "apple_native_" + digest, appleStatusCode: 1, appleCurrentProofHash: digest,
      originalTransactionId: "origin", applePaidPeriodEndEpochSeconds: f.period.endEpochSeconds} :
    {source: "android", originEventId: "play_native_" + digest, playPurchaseTokenHash: digest});
  const routeTerms = {provider: "litellm", model: "pro-model", minimumReservationEurMicros: 100000};
  Object.assign(f.policy.plans.creator.routes[0], routeTerms);
  const documents = initial(f);
  documents["users/A"].aiConsentGiven = true;
  const db = memory(documents);
  const p = ports(db);
  const record = createVerifiedFundingRecorder({db, now: () => NOW, readLifecycle: p.readAccountWriteLifecycle,
    recordLifecycle: p.recordAccountWriteLifecycle});
  const credit = overrides => record({uid: "A", proof: {...f.proof, ...overrides}});
  const find = name => [...db.data.entries()].find(([key]) => key.includes(name))?.[1];
  const calls = [], remaining = [];
  const gateway = createGodaiGateway({env, HttpsError: Error, getVirtualKey: () => "sk-" + "x".repeat(32),
    getFreeService: () => ({baseUrl: "https://free.invalid", apiKey: "fake"}),
    send: async body => { calls.push(body); return "stub"; }});
  const run = async (id, opts = {}) => {
    const route = chooseRoute("pro", opts.alias);
    const request = {...f.request, provider: route.provider, model: route.alias, estimatedUnitMicros: route.reserve,
      requestId: hash(id), weight: opts.weight ?? 1};
    const result = await db.runTransaction(async transaction => {
      const prepared = await prepareGodaiAdmission({env: {...env, ...opts.flags}, transaction, firestore: db,
        uid: "A", route, request, now: NOW, ...p});
      return prepared.allowed ? {...request, godaiTicket: prepared.commit(), remaining: prepared.quota.remaining} : prepared;
    });
    if (result.allowed === false) return result.reason;
    remaining.push(result.remaining);
    return gateway.complete({uid: "A", usage: result, prompt: "local"});
  };
  return {db, calls, run, find, credit, f, remaining};
}

for (const provider of ["app_store", "play_store"]) {
  test(provider + ": only a confirmed receipt enables Pro; retries and refunds cannot spend", async () => {
    const h = harness(provider, provider === "app_store");
    assert.equal(await h.run("id"), "paid_funding_missing");
    assert.equal(h.calls.length, 0);
    assert.equal((await h.credit()).status, "credited");
    assert.equal(await h.run("id", {weight: 2}), "stub");
    assert.equal(h.find("aiPaidFunding").reservedEurMicros, 200000);
    assert.equal(h.find("godaiMonths").reservedEurMicros, 200000);
    assert.equal(await h.run("id"), "paid_request_already_reserved");
    assert.equal((await h.credit({status: "refunded", observedAtMillis: NOW})).status, "frozen");
    assert.equal(await h.run("id2"), "paid_funding_frozen");
    assert.equal(h.calls.length, 1);
    assert.equal(h.calls[0].model, "pro-model");
    assert.equal(h.calls[0].user, hash("A"));
    assert.equal(h.calls[0].baseUrl, "https://paid.invalid/v1");
    assert.equal(h.find("aiTextRouteBudgets"), undefined);
  });
}

test("last exact reservation is allowed once, exhaustion leaves the next request untouched", async () => {
  const h = harness();
  await h.credit();
  const funds = h.find("aiPaidFunding");
  funds.reservedEurMicros = funds.creditedEurMicros - 100000;
  assert.equal(await h.run("last"), "stub");
  assert.deepEqual(h.remaining, [0]);
  assert.equal(await h.run("more"), "paid_funding_exhausted");
  assert.equal(h.find("godaiMonths").monthCount, 1);
  assert.equal(h.find("aiTextRouteBudgets"), undefined);
  assert.equal(h.calls.length, 1);
});

test("no paid switches, no receipt ownership, missing consent, changed plan or schema: no dispatch", async () => {
  const h = harness();
  await h.credit();
  for (const key of ["GODAI_PROVIDER_SPEND_APPROVED", "AI_REVENUE_FUNDING_ENABLED", "AI_PAID_POLICY_V1_ENABLED"]) {
    assert.equal(await h.run("id", {flags: {[key]: "false"}}), "paid_policy_not_enabled");
  }
  for (const [object, field, invalid] of [
    [h.find("aiFundingReceiptClaims"), "uidHash", hash("B")],
    [h.find("aiPaidFunding"), "currency", "USD"],
    [h.db.data.get("adminConfig/aiPaidPolicy"), "schemaVersion", 1],
    [h.db.data.get("users/A"), "aiConsentGiven", false],
    [h.find("entitlements/ai"), "status", "revoked"],
    [h.find("entitlements/ai"), "plan", "studio"],
  ]) {
    const saved = object[field];
    object[field] = invalid;
    assert.notEqual(await h.run("id"), "stub");
    object[field] = saved;
  }
  assert.equal(h.calls.length, 0);
  assert.equal(h.find("aiPaidFunding").reservedEurMicros, 0);
  assert.equal(h.find("aiTextRouteBudgets"), undefined);
  assert.equal(h.find("aiRequestAdmissions"), undefined);
  assert.equal(await h.run("free", {alias: "free-model"}), "stub");
  assert.equal(h.calls[0].baseUrl, "https://free.invalid/v1");
  assert.equal(h.find("aiPaidFunding").reservedEurMicros, 0);
});

test("Stripe webhook status without a verified paid period is never an EUR receipt", async () => {
  const h = harness();
  const subscription = {...h.f.entitlement, provider: "stripe", source: "stripe_webhook",
    purchaseReference: "sub_fixture", stripeEventId: "evt_local", stripeEventCreatedAtSeconds: NOW / 1000,
    originEventId: "stripe_" + hash("evt_local"), paidAiPeriod: undefined};
  assert.equal(godaiPlan(subscription, NOW), "pro");
  h.db.data.set("users/A/entitlements/ai", subscription);
  assert.equal(await h.run("stripe"), "paid_period_unverified");
  assert.equal(h.calls.length, 0);
  assert.equal(h.find("aiTextRouteBudgets"), undefined);
});
