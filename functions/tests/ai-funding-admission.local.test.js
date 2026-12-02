"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const {createVerifiedFundingRecorder} = require("../src/security/paid-ai-funding-recorder");
const {prepareAiFundingAdmission} = require("../src/security/ai-funding-admission");
const {MONTHLY_EUR_MICROS, RESERVATION_EUR_MICROS, REVISION} = require("../src/security/vertex-text-route");
const {allocationContext} = require("../src/security/paid-ai-allocation");
const {receiptKey} = require("../src/security/paid-ai-funding-policy");
const {fundingFixture, memory, initial, ports, NOW} = require("./helpers/ai-funding-fixtures");
function harness() {
  const f = fundingFixture(), db = memory(initial(f)), p = ports(db);
  const record = createVerifiedFundingRecorder({db, now: () => NOW, readLifecycle: p.readAccountWriteLifecycle, recordLifecycle: p.recordAccountWriteLifecycle});
  const run = (id, options = {}) => db.runTransaction(async transaction => {
    const uid = options.uid || "A", staff = uid === "team";
    const result = await prepareAiFundingAdmission({transaction, firestore: db, uid, expectedRole: staff ? "admin" : "user",
      expectedPlan: uid === "A" ? "creator" : null, request: {...f.request, requestId: id}, now: NOW,
      boundedTextRoute: true, fundingEnabled: true, paidPolicyEnabled: true, ...p, ...options});
    if (!result.allowed) throw Error(result.reason);
    result.commit(); transaction.set(db.doc(`users/${uid}/aiUsage/day`), {lastRequest: id});
    return result;
  });
  return {f, db, record, run};
}
test("paid use cannot fall back to operator funds when net proof is missing", async () => {
  const h = harness(); await assert.rejects(h.run("missing"), /paid_funding_missing/);
  assert.equal(h.db.data.has("aiTextRouteBudgets/2026-02"), false);
  assert.equal([...h.db.data.keys()].some(p => p.includes("aiPaidRequests")), false);
});
test("gross-only receipts, estimated proceeds, unknown currency and unreviewed reserves cannot mint funds", async () => {
  for (const change of [{source: "apple_gross_price"}, {source: "apple_estimated_proceeds"}, {netEurMicros: undefined},
    {currency: "USD"}, {observedAtMillis: NOW + 1}, {purchaseReference: "other"}, {status: "pending"}, {netEurMicros: 1}]) {
    const h = harness(); await assert.rejects(h.record({uid: "A", proof: {...h.f.proof, ...change}}));
    assert.equal([...h.db.data.keys()].some(p => p.includes("aiPaidFunding")), false);
  }
  const h = harness(); delete h.f.policy.plans.creator.products[0].refundReserveEurMicros;
  h.db.data.set("adminConfig/aiPaidPolicy", h.f.policy);
  await assert.rejects(h.record({uid: "A", proof: h.f.proof}), /terms_unreviewed/);
});
test("confirmed net credit is idempotent and paid consumption never touches full operator pool", async () => {
  const h = harness(); assert.equal((await h.record({uid: "A", proof: h.f.proof})).status, "credited");
  assert.equal((await h.record({uid: "A", proof: h.f.proof})).status, "duplicate");
  const row = {month: "2026-02", currency: "EUR", revision: REVISION, reservedEurMicros: MONTHLY_EUR_MICROS};
  h.db.data.set("aiTextRouteBudgets/2026-02", row);
  const result = await h.run("funded"); assert.equal(result.pool, "paid");
  assert.deepEqual(h.db.data.get("aiTextRouteBudgets/2026-02"), row);
  const context = allocationContext(h.f);
  assert.equal(h.db.data.get(`users/A/aiPaidFunding/${context.termID}`).reservedEurMicros, RESERVATION_EUR_MICROS);
});
test("team and free cost routing share unchanged 2 EUR operator allowance, not customer funding", async () => {
  const h = harness(); await h.record({uid: "A", proof: h.f.proof});
  assert.equal((await h.run("team", {uid: "team"})).pool, "operator");
  assert.equal((await h.run("free", {uid: "free"})).pool, "operator");
  assert.equal(h.db.data.get("aiTextRouteBudgets/2026-02").reservedEurMicros, 2 * RESERVATION_EUR_MICROS);
  const context = allocationContext(h.f); assert.equal(h.db.data.get(`users/A/aiPaidFunding/${context.termID}`).reservedEurMicros, 0);
});
test("operator exhaustion rolls customer reservations and daily writes back even in legacy combined mode", async () => {
  const h = harness();
  h.db.data.set("aiTextRouteBudgets/2026-02", {month: "2026-02", currency: "EUR", revision: REVISION, reservedEurMicros: MONTHLY_EUR_MICROS});
  await assert.rejects(h.run("stopped", {fundingEnabled: false}), /text_monthly_budget_reached/);
  assert.equal([...h.db.data.keys()].some(p => /aiPaidRequests|aiPaidBudgets|aiUsage|aiRequestAdmissions/.test(p)), false);
});
test("same request remains blocked across funding-mode and month changes", async () => {
  const h = harness(); await h.run("same", {uid: "team", fundingEnabled: false});
  await assert.rejects(h.run("same", {uid: "team", now: Date.UTC(2026, 2, 1)}), /already_reserved/);
  assert.equal(h.db.data.has("aiTextRouteBudgets/2026-03"), false);
});
for (const [name, change] of [
  ["role change", h => { h.db.data.set("users/A", {role: "admin"}); }],
  ["entitlement change", h => { h.db.data.set("users/A/entitlements/ai", {...h.f.entitlement, plan: "studio"}); }],
  ["deletion", h => { h.db.data.set("accountCommerceLifecycle/A", {status: "deleting"}); }],
  ["account pause", h => { h.db.data.set("users/A", {role: "user", aiAccessEnabled: false}); }],
]) test(`${name} cannot use a stale pool choice`, async () => {
  const h = harness(); await h.record({uid: "A", proof: h.f.proof}); change(h); await assert.rejects(h.run("stale"));
  assert.equal([...h.db.data.keys()].some(p => p.startsWith("aiRequestAdmissions/")), false);
});
test("refund/dispute or changed evidence freezes funding and original proof cannot refill/unfreeze it", async () => {
  const h = harness(); await h.record({uid: "A", proof: h.f.proof}); await h.run("before");
  assert.equal((await h.record({uid: "A", proof: {...h.f.proof, status: "refunded", netEurMicros: 0, observedAtMillis: NOW}})).status, "frozen");
  await assert.rejects(h.run("after"), /paid_funding_frozen/);
  await h.record({uid: "A", proof: h.f.proof}); await assert.rejects(h.run("again"), /paid_funding_frozen/);
});
test("one provider receipt cannot credit another account or recreate a deleted funding balance", async () => {
  const h = harness(); await h.record({uid: "A", proof: h.f.proof});
  h.db.data.set("users/B", {role: "user"}); h.db.data.set("users/B/entitlements/ai", h.f.entitlement);
  await assert.rejects(h.record({uid: "B", proof: h.f.proof}), /funding_claim_conflict/);
  const context = allocationContext(h.f); h.db.data.delete(`users/A/aiPaidFunding/${context.termID}`);
  await assert.rejects(h.record({uid: "A", proof: h.f.proof}), /missing_state/);
  assert.equal(h.db.data.get(`aiFundingReceiptClaims/${receiptKey(h.f.period)}`).status, "confirmed");
});
test("disabled paid policy, schema-1 contract and unpriced routes cannot spend operator money", async () => {
  const h = harness(); await assert.rejects(h.run("disabled", {paidPolicyEnabled: false}), /paid_policy_not_enabled/);
  await assert.rejects(h.run("other-route", {request: {...h.f.request, requestId: "route", model: "unpriced"}}), /funding_route_unpriced/);
  h.db.data.set("adminConfig/aiPaidPolicy", {...h.f.policy, schemaVersion: 1});
  await assert.rejects(h.run("schema1"), /paid_funding_requires_schema2/);
  assert.equal(h.db.data.has("aiTextRouteBudgets/2026-02"), false);
});
test("corrupt confirmed funding never becomes an empty usable balance", async () => {
  const h = harness(); await h.record({uid: "A", proof: h.f.proof});
  const context = allocationContext(h.f), key = `users/A/aiPaidFunding/${context.termID}`;
  h.db.data.set(key, {...h.db.data.get(key), reservedEurMicros: "0"});
  await assert.rejects(h.run("corrupt"), /paid_funding_invalid/);
});
test("one reconciled report line cannot be reused to finance distinct purchases", async () => {
  const h = harness(); await h.record({uid: "A", proof: h.f.proof});
  const next = fundingFixture({reference: "different-paid-receipt"});
  h.db.data.set("users/A/entitlements/ai", next.entitlement);
  await assert.rejects(h.record({uid: "A", proof: next.proof}), /funding_evidence_already_claimed/);
  assert.equal([...h.db.data.keys()].filter(p => p.includes("/aiPaidFunding/")).length, 1);
});
