"use strict";
const test = require("node:test"), assert = require("node:assert/strict"), fs = require("node:fs"), path = require("node:path");
const {initializeTestEnvironment, assertFails, assertSucceeds} = require("@firebase/rules-unit-testing");
const {initializeApp, deleteApp} = require("firebase-admin/app"), {getFirestore, FieldValue} = require("firebase-admin/firestore");
const {doc, getDoc, setDoc} = require("firebase/firestore");
const {readAccountWriteLifecycle, recordAccountWriteLifecycle} = require("../src/security/account-commerce-lifecycle");
const {createSubscriptionPurchaseHandlers} = require("../src/payments/subscription-purchase-exports");
const {createGooglePlayRtdnWorker} = require("../src/payments/google-play-rtdn-worker");
const {createGooglePlayNativeStore} = require("../src/payments/google-play-native-store");
const {resolveGooglePlaySubscriptionState} = require("../src/payments/google-play-state");
const {readRtdn} = require("../src/payments/google-play-rtdn-policy");
const f = require("./helpers/google-play-rtdn-fixtures");
let env, app, db;
function harness() {
  const io = f.deps(db);
  Object.assign(io.deps, {readLifecycle: readAccountWriteLifecycle, recordLifecycle: recordAccountWriteLifecycle,
    timestamp: () => FieldValue.serverTimestamp(), deleteField: () => FieldValue.delete()});
  return {...io, worker: createGooglePlayRtdnWorker(io.deps, f.config)};
}
test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(127\.0\.0\.1|localhost):8187$/);
  env = await initializeTestEnvironment({projectId: "demo-skydown-catalog", firestore: {host: "127.0.0.1", port: 8187,
    rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
  app = initializeApp({projectId: "demo-skydown-catalog"}, "play-rtdn-local"); db = getFirestore(app);
});
test.beforeEach(async () => {
  await env.clearFirestore();
  for (const [p, data] of Object.entries(f.initial())) await db.doc(p).set(data);
});
test.after(async () => { if (db) await db.terminate(); if (app) await deleteApp(app); if (env) await env.cleanup(); });
test("parallel duplicate RTDN deliveries acquire one lease and cause one ACK", async () => {
  const h = harness(); let unblock, started; const waiting = new Promise(resolve => { unblock = resolve; }), began = new Promise(resolve => { started = resolve; });
  const fetch = h.deps.fetchPurchase;
  h.deps.fetchPurchase = async args => { started(); await waiting; return fetch(args); };
  const first = h.worker(f.event()); await began;
  const duplicates = await Promise.allSettled([h.worker(f.event()), h.worker(f.event("same-token-other-message"))]);
  assert.ok(duplicates.every(r => r.status === "rejected")); assert.equal(h.calls.ack, 0);
  unblock(); assert.equal((await first).status, "active"); await h.worker(f.event()); assert.equal(h.calls.ack, 1);
  assert.equal((await db.doc("users/A").get()).data().quotaPlan, "creator");
});
test("profile/canonical/event/admission commit together and no raw token is stored", async () => {
  const h = harness(); await h.worker(f.event());
  await db.runTransaction(async tx => {
    const user = await tx.get(db.doc("users/A")), canonical = await tx.get(db.doc("users/A/entitlements/ai")), gate = await tx.get(db.doc("aiSubscriptionPurchaseGates/A"));
    assert.equal(user.data().aiSubscriptionStatus, "active"); assert.equal(canonical.data().status, "active"); assert.equal(gate.data().status, "confirmed");
    assert.equal(canonical.data().playPurchaseTokenHash, user.data().aiSubscriptionPlayTokenHash);
    assert.equal(canonical.data().policyRevision, undefined); assert.equal(canonical.data().periodStartEpochSeconds, 0);
    assert.equal(JSON.stringify([user.data(), canonical.data(), gate.data()]).includes(f.TOKEN), false);
  });
});
test("a failed transaction cannot leave only the customer profile activated", async () => {
  const h = harness(); h.deps.canonicalPayload = (state, meta) => ({...state, ...meta, invalidTestField: undefined});
  await assert.rejects(h.worker(f.event()));
  assert.equal((await db.doc("users/A").get()).data().quotaPlan, "free");
  assert.equal((await db.doc("users/A/entitlements/ai").get()).exists, false);
  assert.equal((await db.doc("aiSubscriptionPurchaseGates/A").get()).data().status, "reserved");
  const key = readRtdn(f.event(), f.config).eventID;
  assert.equal((await db.doc(`googlePlayRtdnEvents/${key}`).get()).data().status, "retry");
});
test("native and closed-app completion of the same verified receipt do not overwrite or activate twice", async () => {
  const h = harness(), native = createGooglePlayNativeStore(h.deps), purchase = f.purchase();
  const state = resolveGooglePlaySubscriptionState({purchase, productIdToPlan: {"play.creator.month": "creator"}, nowEpochSeconds: f.NOW / 1000});
  const prepared = await native.prepare({uid: "A", packageName: f.PACKAGE, purchaseToken: f.TOKEN, purchase, state});
  await h.worker(f.event()); const before = (await db.doc("users/A/entitlements/ai").get()).data();
  assert.equal((await native.apply(prepared)).duplicated, true);
  const after = (await db.doc("users/A/entitlements/ai").get()).data(); assert.equal(after.version, before.version);
});
test("role/deletion change while ACK is pending blocks stale writes and account recreation", async () => {
  const h = harness(), ack = h.deps.acknowledge;
  h.deps.acknowledge = async args => {
    await ack(args); await db.doc("accountCommerceLifecycle/A").set({status: "deleting"}); await db.doc("users/A").delete();
  };
  assert.equal((await h.worker(f.event())).status, "review_required");
  assert.equal((await db.doc("users/A").get()).exists, false); assert.equal((await db.doc("users/A/entitlements/ai").get()).exists, false);
});
test("Play admission creates a private account-hash mapping before the app can open the Store", async () => {
  const h = harness(); await db.doc("aiSubscriptionPurchaseGates/A").delete(); await db.doc(`playSubscriptionAccounts/${f.accountHash("A")}`).delete();
  const gate = createSubscriptionPurchaseHandlers(h.deps).gate;
  await gate.reserve({uid: "A", requestID: "22222222-2222-4222-8222-222222222222", provider: "play_store", plan: "creator", period: "monthly", productID: "play.creator.month"});
  assert.equal((await db.doc(`playSubscriptionAccounts/${f.accountHash("A")}`).get()).data().uid, "A");
  assert.equal((await h.worker(f.event())).status, "active");
});
test("private mapping, token leases, dedupe and allowance are unreadable/unwritable even by owner clients", async () => {
  const h = harness(); await h.worker(f.event()); const parsed = readRtdn(f.event(), f.config);
  for (const role of ["user", "owner"]) {
    const client = env.authenticatedContext("A", {role}).firestore();
    for (const p of [`playSubscriptionAccounts/${f.accountHash("A")}`, `googlePlayRtdnEvents/${parsed.eventID}`, `googlePlayRtdnTokens/${parsed.tokenID}`, "googlePlayRtdnBudgets/2026-11-06"]) {
      await assertFails(getDoc(doc(client, p))); await assertFails(setDoc(doc(client, p), {status: "active"}));
    }
  }
});
test("missing account binding is review-only, with a token-free owner review record", async () => {
  const h = harness(); await db.doc(`playSubscriptionAccounts/${f.accountHash("A")}`).delete();
  assert.equal((await h.worker(f.event())).status, "review_required"); assert.equal(h.calls.ack, 0);
  const p = `aiSubscriptionReview/play_rtdn_${readRtdn(f.event(), f.config).eventID}`;
  const client = env.authenticatedContext("review-owner", {role: "owner"}).firestore();
  const review = await assertSucceeds(getDoc(doc(client, p))); assert.equal(review.data().reason, "account_mapping_missing");
  assert.equal(JSON.stringify(review.data()).includes(f.TOKEN), false);
  await assertFails(getDoc(doc(env.authenticatedContext("A").firestore(), p)));
});
