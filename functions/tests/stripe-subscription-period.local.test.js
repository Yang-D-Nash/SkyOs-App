"use strict";
// Local snapshots and an in-memory transaction adapter only. No provider, Firebase SDK or network IO.
const test = require("node:test"), assert = require("node:assert/strict");
const fs = require("node:fs"), path = require("node:path"), vm = require("node:vm");
const {resolveStripeSubscriptionPeriod: resolve, resolveStripeEventPeriod: eventPeriod} = require("../src/payments/stripe-subscription-period");
const {memoryFirestore} = require("./helpers/chat-memory-firestore");
const {initial, input, fixture, NOW} = require("./helpers/stripe-subscription-fixtures");
const crypto = require("node:crypto");
const {createStripeWebhookHandler} = require("../src/payments/stripe-webhook-handler");
const {verifyStripeWebhookSignature} = require("../src/payments/stripe-checkout");
const LEGACY = "2024-06-20", MODERN = "2025-03-31.basil", CURRENT = "2026-09-30.clover";
const START = NOW/1000-100, END = NOW/1000+86400;
function subscription(shape = "item") {
  const value = input({type: "customer.subscription.updated"}).object;
  value.items.has_more = false; value.items.total_count = 1; value.items.data[0].quantity = 1;
  value.items.data[0].subscription = value.id;
  if (shape !== "legacy") Object.assign(value.items.data[0], {current_period_start: START, current_period_end: END});
  if (shape === "item") { delete value.current_period_start; delete value.current_period_end; }
  return value;
}
function event(object, version = MODERN) { return {event: {type: "customer.subscription.updated", api_version: version}, object}; }
for (const [label, shape, version, source] of [["pre-Basil", "legacy", LEGACY, "legacy_subscription"],
  ["Basil", "item", MODERN, "subscription_item"], ["later named version", "item", CURRENT, "subscription_item"],
  ["version omitted legacy snapshot", "legacy", undefined, "legacy_subscription"],
  ["matching dual shape", "dual", MODERN, "subscription_item"]]) {
  test(`period compatibility: ${label}`, () => {
    const value = subscription(shape), before = structuredClone(value);
    assert.deepEqual(resolve(value, version), {ok: true, priceID: "price_creator", start: START, end: END, source, apiVersion: version ?? null});
    assert.deepEqual(value, before);
  });
}
test("annual range and unexpanded price ID retain provider seconds without monthly guesses", () => {
  const value = subscription(); value.items.data[0].current_period_end = START+366*86400;
  value.items.data[0].price = "price_creator";
  assert.equal(resolve(value, MODERN).end, START+366*86400);
});
const invalidCases = [
  ["Basil root-only period", v => {delete v.items.data[0].current_period_start; delete v.items.data[0].current_period_end;
    v.current_period_start = START; v.current_period_end = END;}, "stripe_item_period_missing"],
  ["all periods missing", v => {delete v.items.data[0].current_period_start; delete v.items.data[0].current_period_end;}, "stripe_period_missing", LEGACY],
  ["partial item period", v => {delete v.items.data[0].current_period_start;}, "stripe_item_period_invalid"],
  ["partial legacy fields cannot hide behind item period", v => {v.current_period_end = END;}, "stripe_legacy_period_invalid"],
  ["contradictory complete period pairs", v => {v.current_period_start = START; v.current_period_end = END+1;}, "stripe_period_conflict"],
  ["zero items", v => {v.items.data = [];}, "stripe_subscription_items_ambiguous"],
  ["multiple items even with same SKU", v => {v.items.data.push(structuredClone(v.items.data[0]));}, "stripe_subscription_items_ambiguous"],
  ["truncated item list", v => {v.items.has_more = true;}, "stripe_subscription_items_ambiguous"],
  ["conflicting total count", v => {v.items.total_count = 2;}, "stripe_subscription_items_ambiguous"],
  ["malformed pagination flag", v => {v.items.has_more = "false";}, "stripe_subscription_items_ambiguous"],
  ["multiple seats", v => {v.items.data[0].quantity = 2;}, "stripe_subscription_item_invalid"],
  ["price missing despite metadata fallback", v => {delete v.items.data[0].price; v.metadata = {priceId: "price_creator"};}, "stripe_subscription_item_invalid"],
  ["metadata price contradicts item", v => {v.metadata = {priceId: "price_studio"};}, "stripe_price_conflict"],
  ["foreign item subscription", v => {v.items.data[0].subscription = "sub_other";}, "stripe_item_subscription_conflict"],
  ["thin object instead of subscription snapshot", v => {delete v.items; delete v.object;}, "stripe_subscription_snapshot_required"],
];
for (const [label, mutate, reason, version = MODERN] of invalidCases) test(`rejects ${label}`, () => {
  const value = subscription(); mutate(value); assert.deepEqual(resolve(value, version), {ok: false, reason});
});
for (const bad of [null, "1793951900", 0, -1, 1.5, NaN, Infinity, Number.MAX_SAFE_INTEGER, NOW])
  test(`rejects invalid timestamp ${String(bad)}`, () => {
    const value = subscription(); value.items.data[0].current_period_start = bad;
    assert.equal(resolve(value, MODERN).reason, "stripe_item_period_invalid");
  });
test("period end must be strictly after start, including legacy snapshots", () => {
  for (const shape of ["legacy", "item"]) for (const end of [START, START-1]) {
    const value = subscription(shape), target = shape === "legacy" ? value : value.items.data[0];
    target.current_period_end = end; assert.equal(resolve(value, shape === "legacy" ? LEGACY : MODERN).ok, false);
  }
});
for (const version of ["", "basil", "2025-02-30.basil", {}, 20250331]) test(`rejects malformed API version ${JSON.stringify(version)}`, () => {
  assert.equal(resolve(subscription(), version).reason, "stripe_api_version_invalid");
});
test("checkout reference alone never turns expiry/creation into a billing period", () => {
  const value = input(); value.event.api_version = MODERN; value.object.created = START; value.object.expires_at = END;
  Object.assign(value.object, {current_period_start: START, current_period_end: END});
  assert.deepEqual(eventPeriod(value), {ok: true, priceID: "price_creator", start: 0, end: 0,
    source: "checkout_unavailable", apiVersion: MODERN});
});
test("checkout preserves only the same Stripe purchase and price, never a foreign/old period", () => {
  const value = input(), previous = {provider: "stripe", purchaseReference: "sub_local", productId: "price_creator",
    periodStartEpochSeconds: START, periodEndEpochSeconds: END};
  assert.equal(eventPeriod({...value, previous}).source, "same_subscription_snapshot");
  for (const change of [{provider: "app_store"}, {purchaseReference: "sub_other"}, {productId: "price_studio"}, {periodStartEpochSeconds: 0}])
    assert.equal(eventPeriod({...value, previous: {...previous, ...change}}).end, 0);
});
test("expanded checkout uses the same item adapter; contradictory price/partial period is rejected", () => {
  const value = input(); value.event.api_version = MODERN; value.object.subscription = subscription();
  assert.equal(eventPeriod(value).end, END);
  value.object.metadata.priceId = "price_studio"; assert.equal(eventPeriod(value).reason, "stripe_price_conflict");
  value.object.metadata.priceId = "price_creator"; delete value.object.subscription.items.data[0].current_period_end;
  assert.equal(eventPeriod(value).reason, "stripe_item_period_invalid");
});
test("checkout with missing subscription or mismatched event type is not a grant", () => {
  const value = input(); delete value.object.subscription;
  assert.equal(eventPeriod(value).reason, "stripe_subscription_reference_missing");
  value.object.subscription = "sub_local"; value.event.type = "customer.subscription.updated";
  assert.equal(eventPeriod(value).reason, "stripe_checkout_snapshot_invalid");
});
test("expanded paid checkout cannot override a canceled subscription or bind a foreign customer", () => {
  const value = input(); value.event.api_version = MODERN; value.object.subscription = subscription();
  value.object.subscription.status = "canceled";
  assert.equal(eventPeriod(value).reason, "stripe_checkout_subscription_status_conflict");
  value.object.subscription.status = "active"; value.object.subscription.customer = "cus_other";
  assert.equal(eventPeriod(value).reason, "stripe_checkout_customer_conflict");
});
for (const [type, expectedStatus, expectedGate] of [["checkout.session.expired", "expired", "canceled"],
  ["checkout.session.completed", "checkout_pending", "reserved"]])
  test(`${type} with no subscription remains recoverable, never grants access`, async () => {
    const f = fixture(memoryFirestore(initial())), value = input({type, paid: false}); value.object.subscription = null;
    value.event.api_version = MODERN; assert.equal((await f.apply(value)).reviewRequired, false);
    assert.equal(f.db.data.get("users/A").aiSubscriptionStatus, expectedStatus);
    assert.equal(f.db.data.get("users/A").quotaPlan, "free");
    assert.equal(f.db.data.get("aiSubscriptionPurchaseGates/A").status, expectedGate);
    assert.equal(f.db.data.get("users/A/entitlements/ai").periodEndEpochSeconds, 0);
  });
async function settled() {
  const f = fixture(memoryFirestore(initial())); await f.apply(input());
  f.db.data.get("users/A").aiTextRequestsPerDay = 7;
  return f;
}
function renewal(id = "evt_renewal", shape = "item", version = MODERN) {
  const value = input({type: "customer.subscription.updated", id, created: NOW/1000});
  value.object = subscription(shape); value.event.api_version = version; return value;
}
for (const [shape, version] of [["legacy", LEGACY], ["item", MODERN], ["dual", CURRENT]])
  test(`atomic ${shape} renewal updates matching profile/canonical periods without quota reset`, async () => {
    const f = await settled(), value = renewal("evt_renewal", shape, version);
    await f.apply(value);
    const profile = f.db.data.get("users/A"), canonical = f.db.data.get("users/A/entitlements/ai");
    assert.equal(profile.aiSubscriptionCurrentPeriodEndEpochSeconds, END);
    assert.equal(canonical.periodStartEpochSeconds, START); assert.equal(canonical.periodEndEpochSeconds, END);
    assert.equal(profile.aiTextRequestsPerDay, 7);
    assert.equal((await f.apply(value)).duplicated, true); assert.equal(f.db.data.get("users/A").aiTextRequestsPerDay, 7);
    const rows = [...f.db.data.entries()].filter(([p]) => p.startsWith("users/A/entitlementEvents/"));
    assert.equal(rows.length, 2); assert.ok(rows.some(([, row]) => row.stripeApiVersion === version));
  });
for (const [label, mutate, reason, version = MODERN] of invalidCases)
  test(`invalid ${label} leaves paid projection, admission and quotas untouched; private review only`, async () => {
    const f = await settled(), value = renewal(`evt_invalid`, "item", version);
    mutate(value.object); const before = structuredClone([...f.db.data]);
    assert.equal((await f.apply(value)).reviewRequired, true);
    for (const [key, data] of before) assert.deepEqual(f.db.data.get(key), data, key);
    const review = [...f.db.data.entries()].filter(([key]) => key.startsWith("aiSubscriptionReview/"));
    assert.equal(review.length, 1); assert.equal(review[0][1].reason, reason);
    assert.equal(f.db.data.size, before.length+1);
  });
test("unknown lifecycle status is reviewed, not normalized into a revocation", async () => {
  const f = await settled(), value = renewal(); value.object.status = "future_unknown_state";
  assert.equal((await f.apply(value)).reviewRequired, true); assert.equal(f.db.data.get("users/A").aiSubscriptionStatus, "active");
});
test("expanded paid checkout settles from item period without inventing financed AI funds", async () => {
  const f = fixture(memoryFirestore(initial())), value = input(); value.event.api_version = MODERN;
  value.object.subscription = subscription(); value.object.customer = {id: "cus_local"};
  value.updates.aiSubscriptionStripeSubscriptionId = null; value.updates.aiSubscriptionStripeCustomerId = null;
  await f.apply(value);
  assert.equal(f.db.data.get("users/A").aiSubscriptionStripeSubscriptionId, "sub_local");
  assert.equal(f.db.data.get("users/A").aiSubscriptionStripeCustomerId, "cus_local");
  assert.equal(f.db.data.get("users/A/entitlements/ai").periodEndEpochSeconds, END);
  assert.equal(f.db.data.get("users/A/entitlements/ai").paidAiPeriod, null);
  assert.equal(f.db.data.get("aiSubscriptionPurchaseGates/A").status, "confirmed");
});
test("paid checkout following lifecycle preserves the same verified period and customized quota", async () => {
  const f = await settled(); await f.apply(renewal());
  const value = input({id: "evt_late_checkout", created: NOW/1000+1}); value.event.api_version = MODERN;
  await f.apply(value);
  assert.equal(f.db.data.get("users/A/entitlements/ai").periodStartEpochSeconds, START);
  assert.equal(f.db.data.get("users/A/entitlements/ai").periodEndEpochSeconds, END);
  assert.equal(f.db.data.get("users/A").aiTextRequestsPerDay, 7);
});
test("modern deletion closes access while retaining the evidenced last billing period", async () => {
  const f = await settled(), value = renewal(); value.event.type = "customer.subscription.deleted"; value.object.status = "canceled";
  await f.apply(value);
  assert.equal(f.db.data.get("users/A").quotaPlan, "free");
  assert.equal(f.db.data.get("users/A/entitlements/ai").status, "canceled");
  assert.equal(f.db.data.get("users/A/entitlements/ai").periodEndEpochSeconds, END);
});
test("actual subscription item, not stale composition updates, selects the configured new plan", async () => {
  const f = await settled(), value = renewal(); value.object.items.data[0].price.id = "price_studio";
  await f.apply(value);
  assert.equal(f.db.data.get("users/A").aiSubscriptionPriceId, "price_studio");
  assert.equal(f.db.data.get("users/A").quotaPlan, "studio");
  assert.equal(f.db.data.get("users/A/entitlements/ai").productId, "price_studio");
});
test("modern period projection failure cannot leave a partially updated profile or event", async () => {
  const f = await settled(), before = structuredClone([...f.db.data]);
  const failing = fixture(f.db, {canonicalPayload: () => {throw Error("local projection failure");}});
  await assert.rejects(failing.apply(renewal()), /local projection failure/);
  assert.deepEqual([...f.db.data], before);
});
for (const [shape, version] of [["legacy", LEGACY], ["item", MODERN]])
  test(`signed ${shape} webhook passes real local HMAC verification to transactional adapter`, async () => {
    const f = await settled(), value = renewal("evt_signed", shape, version);
    const body = Buffer.from(JSON.stringify({...value.event, data: {object: value.object}}));
    const secret = "whsec_local_period_only", time = Math.floor(Date.now()/1000);
    const signature = `t=${time},v1=${crypto.createHmac("sha256", secret).update(`${time}.${body}`).digest("hex")}`;
    const handler = createStripeWebhookHandler({loadSecret: () => secret, verifySignature: verifyStripeWebhookSignature,
      processCheckoutSubscription: async () => ({handled: false}),
      processSubscriptionLifecycle: async (type, object, e) => ({handled: true, ...await f.apply({...value, object, event: e})}),
      reconcileMerch: () => {throw Error("wrong route");}, logger: {error() {}}});
    const response = {status(code) {this.code = code; return this;}, send() {}, json() {}};
    await handler({method: "POST", rawBody: body, headers: {"stripe-signature": signature}}, response);
    assert.equal(response.code, 200); assert.equal(f.db.data.get("users/A").aiSubscriptionCurrentPeriodEndEpochSeconds, END);
  });
test("legacy composition lifecycle delegates modern item period to the actual transactional adapter", async () => {
  const f = await settled(), source = fs.readFileSync(path.resolve(__dirname, "../index.js"), "utf8");
  const start = source.indexOf("async function processAiSubscriptionLifecycleWebhook("), end = source.indexOf("function parsePrice(", start);
  assert.ok(start > 0 && end > start);
  const context = {nonEmptyString: v => typeof v === "string" && v.trim() ? v.trim() : null,
    resolveAiSubscriptionMetadata: o => ({userId: "A", ...o.metadata}),
    resolveUserDocumentForAiSubscription: async () => ({ref: {id: "A"}, snapshot: await f.db.collection("users").doc("A").get()}),
    resolveUserRole: () => "user", isAiSubscriptionStatusActive: s => s === "active", normalizeAiSubscriptionPlan: v => v,
    USER_QUOTA_PLANS: {creator: "creator"}, USER_ROLES: {admin: "admin", owner: "owner"},
    resolveAiSubscriptionStatusFromLifecycleEvent: (type, o) => type.endsWith("deleted") ? "canceled" : o.status,
    admin: {firestore: {FieldValue: {delete: () => null, serverTimestamp: () => NOW}}},
    resolveAiLimitsUpdateForPlan: f.ports.limitsForPlan, resolveAiLimitsUpdateForRole: f.ports.limitsForRole,
    applySubscriptionUpdateOrReview: f.apply, logger: {info() {}, warn() {}},
    persistVerifiedMembershipMirrorEvent: () => {throw Error("unexpected mirror in same-state renewal");}};
  vm.runInNewContext(source.slice(start, end), context);
  const value = renewal(); const result = await context.processAiSubscriptionLifecycleWebhook(value.event.type, value.object, value.event);
  assert.equal(result.status, "active"); assert.equal(f.db.data.get("users/A").aiSubscriptionCurrentPeriodEndEpochSeconds, END);
  assert.equal(f.db.data.get("users/A/entitlements/ai").periodStartEpochSeconds, START);
});
