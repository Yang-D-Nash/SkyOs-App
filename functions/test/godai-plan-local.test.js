"use strict";
const {test} = require("node:test");
const assert = require("node:assert/strict");
const {createHash} = require("node:crypto");
const {godaiPlan} = require("../src/security/godai-plan");
const {createAppleCurrentStatusSync} = require("../src/payments/apple-current-status-sync");

const now = Date.UTC(2026, 10, 6, 12);
const start = now / 1000, end = start + 86400;
const digest = "a".repeat(64);
const active = {schemaVersion: 2, version: 1, plan: "creator", status: "active", environment: "production",
  productId: "example.month", periodEndEpochSeconds: end};
const apple = {...active, provider: "app_store", source: "ios", originEventId: "apple_native_" + digest,
  periodStartEpochSeconds: start, purchaseReference: "tx1", originalTransactionId: "original1",
  appleCurrentProofHash: digest, appleStatusCode: 1, applePaidPeriodEndEpochSeconds: end};
const play = {...active, provider: "play_store", source: "android", originEventId: "play_native_" + digest,
  purchaseReference: "GPA.example.1", playPurchaseTokenHash: digest};
const stripe = {...active, provider: "stripe", source: "stripe_webhook", priceId: "price_local",
  productId: "price_local", periodStartEpochSeconds: start, purchaseReference: "sub_local",
  stripeEventId: "evt_local", stripeEventCreatedAtSeconds: start,
  originEventId: "stripe_" + createHash("sha256").update("evt_local").digest("hex")};

test("both paid plan keys use Pro for the current term, even if renewal is off; expiry needs no webhook", () => {
  for (const entitlement of [apple, play, {...play, originEventId: "play_rtdn_" + digest}, stripe]) {
    for (const plan of ["creator", "studio"]) {
      const state = {...entitlement, plan, cancelAtPeriodEnd: true};
      assert.equal(godaiPlan(state, now), "pro");
      assert.equal(godaiPlan(state, end * 1000 - 1), "pro");
      assert.equal(godaiPlan(state, end * 1000), "free");
      assert.equal(godaiPlan({...state, periodEndEpochSeconds: end + 86400,
        periodStartEpochSeconds: end}, end * 1000 - 1), "free");
    }
  }
});

test("roles, quotas, manual/backfilled entitlements and unknown status never confer Pro", () => {
  for (const state of [null, undefined, {role: "owner", quotaPlan: "studio", aiSubscriptionPlan: "creator"},
    {...active, provider: "revenuecat"}, {...active, provider: "manual"}]) assert.equal(godaiPlan(state, now), "free");
  for (const state of [apple, play, stripe]) {
    for (const patch of [{plan: "pro"}, {plan: "internal_team"}, {status: "trialing"}, {status: "paused"},
      {status: "canceled"}, {status: "past_due"}, {status: "expired"}, {status: "revoked"}, {status: "checkout_pending"},
      {environment: "sandbox"}, {environment: "test"}, {source: "manual"}, {originEventId: "assert_ai_access_legacy_backfill_123"},
      {purchaseReference: ""}, {productId: ""}, {periodEndEpochSeconds: String(end)}, {periodEndEpochSeconds: end * 1000},
      {periodStartEpochSeconds: start + 1}, {periodEndEpochSeconds: undefined}]) {
      assert.equal(godaiPlan({...state, ...patch}, now), "free");
    }
    assert.equal(godaiPlan(state, NaN), "free");
  }
});

test("provider-specific evidence is mandatory, including a real Stripe subscription period", () => {
  for (const state of [{...apple, appleStatusCode: 5}, {...apple, appleStatusCode: 4},
    {...apple, appleCurrentProofHash: ""}, {...apple, applePaidPeriodEndEpochSeconds: end - 1},
    {...play, playPurchaseTokenHash: ""}, {...play, originEventId: apple.originEventId},
    {...stripe, periodStartEpochSeconds: undefined}, {...stripe, purchaseReference: "cs_local"},
    {...stripe, stripeEventId: "evt_other"}]) assert.equal(godaiPlan(state, now), "free");
});

test("Apple resync accepts lowercase stored production and rejects mismatched or unapproved anchors", async () => {
  const reads = [];
  const sync = createAppleCurrentStatusSync({readStatus: async ({environment}) => {
    reads.push(environment);
    throw Object.assign(new Error("synthetic transport"), {reason: "apple_transport_unavailable"});
  }});
  const decodedTransactions = [{environment: "Production", payload: {originalTransactionId: apple.originalTransactionId}}];
  await assert.rejects(sync.resolve({previous: apple, decodedTransactions}), {reason: "apple_transport_unavailable"});
  const previous = {...apple, environment: "sandbox"};
  await assert.rejects(sync.resolve({previous, decodedTransactions}), {reason: "apple_status_anchor_invalid"});
  await assert.rejects(sync.resolve({previous, decodedTransactions: []}), {reason: "apple_status_environment_not_approved"});
  assert.deepEqual(reads, ["Production"]);
});
