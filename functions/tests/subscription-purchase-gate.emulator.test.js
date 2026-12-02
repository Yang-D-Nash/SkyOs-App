"use strict";
// Actual Firestore transactions and Rules, only the localhost demo project. No store/network API calls.
const test = require("node:test"), assert = require("node:assert/strict"), fs = require("node:fs"), path = require("node:path");
const {initializeTestEnvironment, assertFails} = require("@firebase/rules-unit-testing");
const {initializeApp, deleteApp} = require("firebase-admin/app"), {getFirestore} = require("firebase-admin/firestore");
const {doc, getDoc, setDoc} = require("firebase/firestore");
const {createSubscriptionPurchaseHandlers} = require("../src/payments/subscription-purchase-exports");
const {beginAccountDeletion, readAccountWriteLifecycle, recordAccountWriteLifecycle} = require("../src/security/account-commerce-lifecycle");
const {settings, dependencies, intent} = require("./helpers/subscription-purchase-fixtures");
let env, app, db, gate;
test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(127\.0\.0\.1|localhost):8187$/);
  env = await initializeTestEnvironment({projectId: "demo-skydown-catalog", firestore: {host: "127.0.0.1", port: 8187,
    rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
  app = initializeApp({projectId: "demo-skydown-catalog"}, "subscription-admission-local"); db = getFirestore(app);
  gate = createSubscriptionPurchaseHandlers({...dependencies(db), readLifecycle: readAccountWriteLifecycle, recordLifecycle: recordAccountWriteLifecycle}).gate;
});
test.beforeEach(async () => {
  await env.clearFirestore();
  await db.doc("users/A").set({role: "user", aiAccessEnabled: true});
  await db.doc("appConfig/paymentMethods").set(settings);
});
test.after(async () => { if (db) await db.terminate(); if (app) await deleteApp(app); if (env) await env.cleanup(); });
test("parallel iOS/Play/Stripe starts admit exactly one, including identical retries", async () => {
  const ios = intent();
  const replies = await Promise.allSettled([ios, {...ios}, intent("play_store"), intent("stripe")].map(value => gate.reserve(value)));
  assert.equal(replies.filter(value => value.status === "fulfilled").length, 1);
  assert.equal((await db.doc("aiSubscriptionPurchaseGates/A").get()).data().status, "reserved");
});
test("parallel account deletion and admission cannot both succeed", async () => {
  const results = await Promise.allSettled([gate.reserve(intent()), beginAccountDeletion(db, "A", null)]);
  assert.equal(results.filter(value => value.status === "fulfilled").length, 1);
  const lifecycle = (await db.doc("accountCommerceLifecycle/A").get()).data();
  assert.ok(["active", "deleting"].includes(lifecycle.status));
  if (lifecycle.status === "deleting") assert.equal((await db.doc("aiSubscriptionPurchaseGates/A").get()).exists, false);
});
test("owner and customer cannot read, reset or fabricate admission locks", async () => {
  await gate.reserve(intent());
  for (const role of ["user", "owner"]) {
    const client = env.authenticatedContext("A", {role}).firestore();
    await assertFails(getDoc(doc(client, "aiSubscriptionPurchaseGates/A")));
    await assertFails(setDoc(doc(client, "aiSubscriptionPurchaseGates/A"), {status: "canceled"}));
  }
});
test("late cancellation from previous attempt cannot clear a newer reservation", async () => {
  const old = intent(); await gate.reserve(old); await gate.cancel(old);
  const next = intent("play_store"); await gate.reserve(next);
  await assert.rejects(gate.cancel(old));
  assert.equal((await db.doc("aiSubscriptionPurchaseGates/A").get()).data().requestID, next.requestID);
});
test("profile/canonical disagreement blocks cross-provider purchase after verified settlement", async () => {
  const value = intent(); await gate.reserve(value);
  await gate.confirmVerified({uid: "A", provider: "app_store", productID: value.productID, status: "active"});
  await db.doc("users/A").update({aiSubscriptionStatus: "inactive", aiSubscriptionProvider: "app_store"});
  await db.doc("users/A/entitlements/ai").set({status: "active", provider: "app_store"});
  await assert.rejects(gate.reserve(intent("play_store")), {code: "failed-precondition"});
});
test("confirmed native cancellation plus reviewed deletion cleans the private admission record", async () => {
  const value = intent(); await gate.reserve(value); await gate.cancel(value);
  const operation = await beginAccountDeletion(db, "A", null);
  await gate.cleanupDeletedAccount({uid: "A", operationID: operation.operationId});
  assert.equal((await db.doc("aiSubscriptionPurchaseGates/A").get()).exists, false);
  assert.equal((await db.doc("accountCommerceLifecycle/A").get()).data().status, "deleting");
});
test("authenticated recovery projection survives restart and leaves an old unresolved lock untouched", async () => {
  const value = intent(); await gate.reserve(value);
  await db.doc("aiSubscriptionPurchaseGates/A").update({createdAtMs: 1});
  const handler = createSubscriptionPurchaseHandlers({...dependencies(db), readLifecycle: readAccountWriteLifecycle,
    recordLifecycle: recordAccountWriteLifecycle}).handle;
  const result = await handler({auth: {uid: "A"}, data: {action: "inspect", accountID: "A"}});
  assert.equal(result.admission.status, "reserved"); assert.equal(result.admission.requestID, value.requestID);
  assert.equal((await db.doc("aiSubscriptionPurchaseGates/A").get()).data().status, "reserved");
  assert.equal((await db.doc("users/A/entitlements/ai").get()).exists, false);
});
