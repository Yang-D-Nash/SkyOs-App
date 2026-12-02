"use strict";
// Deterministic memory checks, not a Firestore concurrency or real provider acceptance test.
const test = require("node:test"), assert = require("node:assert/strict");
const {memoryFirestore} = require("./helpers/chat-memory-firestore");
const {fixture, request, paths, PRODUCT} = require("./helpers/merch-checkout-fixtures");
const {RETRY_WINDOW_MS} = require("../src/payments/merch-checkout-request-policy");
function harness(extra = {}) { return fixture(memoryFirestore({[paths().product]: PRODUCT, ...extra})); }
test("V2 rejects bad protocol and unverified/anonymous calls before persistence or provider IO", async () => {
  const f = harness();
  for (const call of [request("A", {checkoutRequestProtocolVersion: 1}), {...request(), app: null}, {...request(), auth: null}]) {
    await assert.rejects(f.handlers.startV2(call));
  }
  assert.equal(f.state.calls.length, 0); assert.equal(f.db.data.has(paths().request), false);
});
test("duplicate start and restarted recovery preserve order, price, inventory and original session", async () => {
  const f = harness(), first = await f.handlers.startV2(request());
  f.state.enabled = false; f.state.secret = "rotated-after-completion";
  assert.deepEqual(await f.handlers.startV2(request()), first);
  assert.deepEqual(await f.restart().recover(request()), {found: true, ...first});
  assert.equal(f.state.normalizations, 1); assert.equal(f.state.calls.length, 1);
  assert.equal(f.db.data.get(paths().product).stockQuantity, 9);
  assert.equal(f.db.data.get(paths().order).paymentStatus, "pending");
  assert.equal(f.db.data.get(paths().order).privateCost, undefined);
  assert.equal(f.db.data.get(paths().financials).privateCost, 12);
});
test("lost provider response resumes immutable original input and idempotency key after restart", async () => {
  const f = harness(); f.state.loseProviderResponse = true;
  await assert.rejects(f.handlers.startV2(request()), /lost provider response/);
  assert.equal(f.db.data.get(paths().request).response, null);
  assert.equal(f.db.data.get(paths().product).stockQuantity, 9);
  const result = await f.restart().recover(request());
  assert.equal(result.sessionId, "cs_local_only"); assert.equal(f.state.sessions.size, 1);
  assert.deepEqual(f.state.calls[0], f.state.calls[1]); assert.equal(f.state.normalizations, 1);
  assert.equal(f.db.data.get(paths().product).stockQuantity, 9);
});
test("changed selection on the same ID cannot reprice or reserve again", async () => {
  const f = harness(); await f.handlers.startV2(request());
  await assert.rejects(f.handlers.startV2(request("A", {totalAmount: 1})), {code: "already-exists"});
  assert.equal(f.state.calls.length, 1); assert.equal(f.state.normalizations, 1);
});
test("unresolved preparations stop on pause, expired retry window or changed provider key", async () => {
  for (const change of [f => { f.state.enabled = false; }, f => { f.state.now += RETRY_WINDOW_MS + 1; },
    f => { f.state.secret = "changed-key"; }]) {
    const f = harness(); f.state.loseProviderResponse = true;
    await assert.rejects(f.handlers.startV2(request())); change(f);
    await assert.rejects(f.restart().recover(request()), {code: "failed-precondition"});
    assert.equal(f.state.calls.length, 1); assert.equal(f.db.data.get(paths().request).response, null);
  }
});
test("missing recovery is not closure; explicit terminal receipt blocks subsequent start", async () => {
  const f = harness(); assert.deepEqual(await f.handlers.recover(request()), {found: false});
  const receipt = await f.handlers.recover(request("A", {action: "close_without_order"}));
  assert.equal(receipt.state, "closed_without_order");
  assert.deepEqual(await f.restart().recover(request()), receipt);
  await assert.rejects(f.handlers.startV2(request()), {code: "failed-precondition"});
  assert.equal(f.state.calls.length, 0); assert.equal(f.db.data.has(paths().order), false);
});
test("accepted order cannot be closed, foreign recovery exposes no order, deletion blocks retries", async () => {
  const f = harness(); await f.handlers.startV2(request());
  assert.equal((await f.handlers.recover(request("A", {action: "close_without_order"}))).state, "order_exists");
  assert.deepEqual(await f.handlers.recover(request("B")), {found: false});
  f.db.data.set("accountCommerceLifecycle/A", {status: "deleting"});
  await assert.rejects(f.handlers.recover(request()), {code: "failed-precondition"});
  assert.equal(f.state.calls.length, 1); assert.equal(f.db.data.get(paths().order).paymentStatus, "pending");
});
test("corrupt owner mapping fails closed without provider IO", async () => {
  const f = harness({[paths().request]: {ownerUID: "B", orderID: paths().order.split("/").at(-1)}});
  await assert.rejects(f.handlers.recover(request()), {code: "not-found"});
  assert.equal(f.state.calls.length, 0);
});
