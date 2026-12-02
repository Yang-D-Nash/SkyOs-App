"use strict";
// Real Firestore transactions and Rules, demo localhost only; Stripe is always an injected fake.
const test = require("node:test"), assert = require("node:assert/strict"), fs = require("node:fs"), path = require("node:path");
const {initializeTestEnvironment, assertFails, assertSucceeds} = require("@firebase/rules-unit-testing");
const {initializeApp, deleteApp} = require("firebase-admin/app"), {getFirestore} = require("firebase-admin/firestore");
const {doc, getDoc, setDoc} = require("firebase/firestore");
const {readOrderLifecycle, recordOrderLifecycle, recordAccountWriteLifecycle,
  beginAccountDeletion} = require("../src/security/account-commerce-lifecycle");
const {fixture, request, paths, PRODUCT} = require("./helpers/merch-checkout-fixtures");
let env, app, db, f;
test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(127\.0\.0\.1|localhost):8187$/);
  env = await initializeTestEnvironment({projectId: "demo-skydown-catalog", firestore: {host: "127.0.0.1", port: 8187,
    rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
  app = initializeApp({projectId: "demo-skydown-catalog"}, "merch-recovery-local"); db = getFirestore(app);
});
test.beforeEach(async () => {
  await env.clearFirestore(); await db.doc(paths().product).set(PRODUCT);
  await db.doc("users/A").set({role: "user"});
  f = fixture(db, {lifecycle: {readOrderLifecycle, recordOrderLifecycle, recordAccountWriteLifecycle}});
});
test.after(async () => { if (db) await db.terminate(); if (app) await deleteApp(app); if (env) await env.cleanup(); });
test("parallel identical V2 starts commit one order, one financial snapshot and one inventory reservation", async () => {
  const results = await Promise.all(Array.from({length: 6}, () => f.handlers.startV2(request())));
  for (const result of results) assert.deepEqual(result, results[0]);
  assert.equal((await db.collection("orders").get()).size, 1);
  assert.equal((await db.collection("orderFinancials").get()).size, 1);
  assert.equal((await db.doc(paths().product).get()).data().stockQuantity, 9);
  assert.equal(f.state.sessions.size, 1);
  assert.equal((await db.doc(paths().order).get()).data().paymentStatus, "pending");
});
test("lost provider response survives a new handler and reuses original journal/provider input", async () => {
  f.state.loseProviderResponse = true; await assert.rejects(f.handlers.startV2(request()), /lost provider response/);
  const result = await f.restart().recover(request());
  assert.equal(result.found, true); assert.equal(result.sessionId, "cs_local_only");
  assert.deepEqual(f.state.calls[0], f.state.calls[1]); assert.equal(f.state.sessions.size, 1);
  assert.equal((await db.doc(paths().product).get()).data().stockQuantity, 9);
  assert.equal((await db.doc(paths().financials).get()).data().privateCost, 12);
  assert.equal((await db.doc(paths().order).get()).data().privateCost, undefined);
});
test("terminal closure racing a start cannot coexist with an accepted order", async () => {
  const [start, close] = await Promise.allSettled([f.handlers.startV2(request()),
    f.handlers.recover(request("A", {action: "close_without_order"}))]);
  assert.equal(close.status, "fulfilled");
  const journal = (await db.doc(paths().request).get()).data(), order = await db.doc(paths().order).get();
  if (close.value.state === "closed_without_order") {
    assert.equal(start.status, "rejected"); assert.equal(journal.state, "closed_without_order");
    assert.equal(order.exists, false); assert.equal((await db.doc(paths().financials).get()).exists, false);
    assert.equal((await db.doc(paths().product).get()).data().stockQuantity, 10); assert.equal(f.state.calls.length, 0);
  } else {
    assert.equal(close.value.state, "order_exists"); assert.equal(start.status, "fulfilled");
    assert.equal(order.exists, true); assert.notEqual(journal.state, "closed_without_order");
    assert.equal((await db.doc(paths().product).get()).data().stockQuantity, 9);
  }
});
test("account deletion racing checkout cannot delete the account and accept a new order", async () => {
  const results = await Promise.allSettled([f.handlers.startV2(request()), beginAccountDeletion(db, "A", null)]);
  assert.equal(results.filter(result => result.status === "fulfilled").length, 1);
  const marker = (await db.doc("accountCommerceLifecycle/A").get()).data();
  if (marker.status === "deleting") {
    assert.equal((await db.doc(paths().order).get()).exists, false); assert.equal(f.state.calls.length, 0);
  } else {
    assert.equal(marker.status, "active"); assert.equal((await db.doc(paths().order).get()).exists, true);
  }
});
test("journals stay server-only; only the actual owner can read private costs, neither client can write them", async () => {
  await f.handlers.startV2(request());
  await db.doc("users/owner").set({role: "owner"});
  for (const role of ["user", "owner"]) {
    const client = env.authenticatedContext(role === "owner" ? "owner" : "A", {role}).firestore();
    await assertFails(getDoc(doc(client, paths().request)));
    await assertFails(setDoc(doc(client, paths().request), {response: {sessionId: "fake"}}));
    await assertFails(setDoc(doc(client, paths().financials), {privateCost: 0}));
    const financialRead = getDoc(doc(client, paths().financials));
    if (role === "owner") assert.equal((await assertSucceeds(financialRead)).data().privateCost, 12);
    else await assertFails(financialRead);
    await assertSucceeds(getDoc(doc(client, paths().order)));
  }
});
