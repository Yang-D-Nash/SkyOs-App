"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const {chooseRoute, nextQuota, productionEnabled, proEnabled} = require("../src/ai/godai-policy");
const {createGodaiGateway} = require("../src/ai/godai-gateway");
const {prepareGodaiAdmission} = require("../src/ai/godai-admission");
const {memory, ports, NOW} = require("../tests/helpers/ai-funding-fixtures");

const env = {GODAI_TEXT_MODE: "production"};
const paid = {...env, GODAI_PROVIDER_SPEND_APPROVED: "true",
  AI_REVENUE_FUNDING_ENABLED: "true", AI_PAID_POLICY_V1_ENABLED: "true"};
const base = {now: Date.parse("2026-07-14T00:00:01Z"), tier: "free", alias: "free-model", amount: 0};
const req = {app: {appId: "test"}, auth: {uid: "alice"}, data: {requestId: "local"}};
const getFreeService = () => ({baseUrl: "https://free.invalid", apiKey: "fake-free"});
const quotaUser = {aiAccessEnabled: true, aiConsentGiven: true};
function fixture() {
  const calls = [];
  const gateway = createGodaiGateway({env, HttpsError: Error, getFreeService,
    getVirtualKey: () => assert.fail("Free must not read the Pro key"),
    send: async body => { calls.push(body); throw new Error("timeout"); }});
  const db = memory({"users/alice": quotaUser});
  const {requestId} = gateway.requestOptions(req);
  const admit = (overrides = {}) => db.runTransaction(async transaction => {
    const request = {kind: "text", provider: "freellmapi", model: "free-model", requestId,
      estimateCurrency: "EUR", weight: 1, estimatedUnitMicros: 0, ...overrides};
    const result = await prepareGodaiAdmission({env, transaction, firestore: db, uid: "alice", now: NOW,
      route: chooseRoute("free"), ...ports(db), request});
    if (!result.allowed) return result;
    return {...request, godaiTicket: result.commit(), remaining: result.quota.remaining};
  });
  return {gateway, calls, db, admit};
}

test("Free only requires split mode, Pro fails closed when any gate is absent", () => {
  assert.equal(productionEnabled(env), true);
  assert.equal(proEnabled(env), false);
  assert.equal(proEnabled(paid), true);
  for (const flag of Object.keys(paid)) assert.equal(proEnabled({...paid, [flag]: undefined}), false);
  assert.equal(chooseRoute("free", "pro-model").allowed, false);
  assert.equal(chooseRoute("pro", "pro-model-fallback").allowed, false);
  assert.equal(chooseRoute("pro", "free-model").reserve, 0);
  assert.equal(chooseRoute("pro").alias, "pro-model");
  const {gateway} = fixture();
  assert.equal(gateway.requestOptions(req).requested, "free-model");
  assert.throws(() => gateway.assertConfigured("pro-model"));
  assert.throws(() => gateway.requestOptions({...req, app: null}));
  const options = id => gateway.requestOptions({...req, data: {requestId: id, idempotencyKey: "test-agent-key"}},
    {agent: true});
  assert.equal(options("first").requestId, options("retry").requestId);
  for (const bad of ["http://free.invalid", "https://free.invalid/v1", "https://x:y@other.invalid"]) {
    const badRoute = createGodaiGateway({env: {...env, AI_GATEWAY_BASE_URL: bad}, getFreeService, HttpsError: Error});
    assert.throws(() => badRoute.assertConfigured("free-model"));
  }
});

test("rolling RPM survives UTC midnight; no cost or bonus bypass", () => {
  const previous = {day: "2026-07-14", dayCount: 10, monthCount: 10, bonus: 0, reservedEurMicros: 0};
  assert.equal(nextQuota({...base, recent: [base.now - 52000, base.now - 49000]}).reason, "godai_rpm_limit");
  assert.equal(nextQuota({...base, previous}).reason, "godai_day_limit");
  assert.equal(nextQuota({...base, previous: {...previous, bonus: 5}}).remaining, 4);
  assert.equal(nextQuota({...base, previous: {...previous, bonus: 5, monthCount: 15}}).reason, "godai_month_limit");
  assert.equal(nextQuota({...base, amount: 1}).allowed, false);
  assert.equal(nextQuota({...base, tier: "pro", alias: "pro-model", amount: 0}).allowed, false);
});

test("a timeout consumes one Free ticket, never calls a paid provider and never debits either pool", async () => {
  const {gateway, db, calls, admit} = fixture();
  assert.equal((await admit({provider: "litellm"})).allowed, false);
  assert.equal((await admit({estimatedUnitMicros: 1})).allowed, false);
  const usage = await admit();
  assert.equal(usage.remaining, 9);
  const dispatch = (uid, data) => gateway.complete({uid, usage: data, prompt: "test"});
  await assert.rejects(dispatch("bob", usage));
  await assert.rejects(dispatch("alice", JSON.parse(JSON.stringify(usage))));
  await assert.rejects(dispatch("alice", {...usage, model: "pro-model", provider: "litellm"}));
  assert.equal(calls.length, 0);
  await assert.rejects(dispatch("alice", usage));
  await assert.rejects(dispatch("alice", usage));
  assert.equal(calls.length, 1);
  assert.equal(calls[0].baseUrl, "https://free.invalid/v1");
  assert.equal(calls[0].apiKey, "fake-free");
  assert.equal(calls[0].user, "");
  assert.equal(calls[0].model, "auto");
  assert.equal((await admit()).reason, "paid_request_already_reserved");
  assert.equal(db.data.get("users/alice/godaiMonths/2026-02").reservedEurMicros, 0);
  assert.equal([...db.data.keys()].some(path => /aiPaid|aiTextRouteBudgets/.test(path)), false);
});
