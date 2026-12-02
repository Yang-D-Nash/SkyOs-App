"use strict";
// Real demo Firestore transactions, no Apple/Google/Stripe IO or live project.
const test = require("node:test"), assert = require("node:assert/strict"), fs = require("node:fs"), path = require("node:path");
const {initializeTestEnvironment} = require("@firebase/rules-unit-testing");
const {initializeApp, deleteApp} = require("firebase-admin/app"), {getFirestore, FieldValue} = require("firebase-admin/firestore");
const {readAccountWriteLifecycle, recordAccountWriteLifecycle, beginAccountDeletion} = require("../src/security/account-commerce-lifecycle");
const {createGooglePlayNativeStore} = require("../src/payments/google-play-native-store");
const {resolveGooglePlaySubscriptionState} = require("../src/payments/google-play-state");
const apple = require("./helpers/apple-native-fixtures"), play = require("./helpers/google-play-rtdn-fixtures");
const merch = require("./helpers/stripe-merch-fixtures");
const stripe = require("./helpers/stripe-subscription-fixtures");
let env, app, db, a;
const lifecycle = {readLifecycle: readAccountWriteLifecycle, recordLifecycle: recordAccountWriteLifecycle,
  timestamp: () => FieldValue.serverTimestamp(), deleteField: () => FieldValue.delete()};
test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(127\.0\.0\.1|localhost):8187$/);
  env = await initializeTestEnvironment({projectId: "demo-skydown-catalog", firestore: {host: "127.0.0.1", port: 8187,
    rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
  app = initializeApp({projectId: "demo-skydown-catalog"}, "payment-compatibility"); db = getFirestore(app);
});
test.beforeEach(async () => {
  await env.clearFirestore(); for (const [p, value] of Object.entries(apple.initial())) await db.doc(p).set(value);
  a = apple.fixture(db, lifecycle);
});
test.after(async () => { if (db) await db.terminate(); if (app) await deleteApp(app); if (env) await env.cleanup(); });
test("parallel Apple duplicates commit one financial projection and one settlement event", async () => {
  await Promise.all(Array.from({length: 5}, () => a.store.apply({uid: "A", state: apple.receipt()})));
  assert.equal((await db.doc("users/A").get()).data().aiSubscriptionStatus, "active");
  assert.equal((await db.doc("users/A/entitlements/ai").get()).data().version, 1);
  assert.equal((await db.collection("users/A/entitlementEvents").get()).size, 1);
  assert.equal((await db.doc("aiSubscriptionPurchaseGates/A").get()).data().status, "confirmed");
});
test("canonical write rejected by Firestore cannot leave only profile access activated", async () => {
  const f = apple.fixture(db, {...lifecycle, canonicalPayload: (state, meta) => ({...state, ...meta, invalid: undefined})});
  await assert.rejects(f.store.apply({uid: "A", state: apple.receipt()}));
  assert.equal((await db.doc("users/A").get()).data().quotaPlan, "free");
  assert.equal((await db.doc("users/A/entitlements/ai").get()).exists, false);
  assert.equal((await db.doc("aiSubscriptionPurchaseGates/A").get()).data().status, "reserved");
});
test("parallel Apple reconciliation and deletion cannot recreate a deleted account", async () => {
  await db.doc("aiSubscriptionPurchaseGates/A").delete();
  const results = await Promise.allSettled([a.store.apply({uid: "A", state: apple.receipt()}), beginAccountDeletion(db, "A", null)]);
  assert.equal(results.filter(result => result.status === "fulfilled").length, 1);
  const marker = (await db.doc("accountCommerceLifecycle/A").get()).data();
  if (marker.status === "deleting") assert.equal((await db.doc("users/A/entitlements/ai").get()).exists, false);
});
test("late Apple empty/stale result cannot erase a newer verified period", async () => {
  const newer = apple.receipt({transactionId: "local-2", signedAtEpochMillis: apple.NOW-100,
    currentPeriodEndEpochSeconds: apple.NOW/1000+172800});
  await a.store.apply({uid: "A", state: newer});
  for (const state of [{status: "inactive"}, apple.receipt()]) await assert.rejects(a.store.apply({uid: "A", state}));
  assert.equal((await db.doc("users/A/entitlements/ai").get()).data().purchaseReference, "local-2");
});
test("Apple and prepared Google receipts racing cannot activate two provider states", async () => {
  await db.doc("aiSubscriptionPurchaseGates/A").delete();
  await db.doc(`playSubscriptionAccounts/${play.accountHash("A")}`).set({uid: "A", schemaVersion: 1});
  const deps = {...play.deps(db).deps, ...lifecycle}, store = createGooglePlayNativeStore(deps), purchase = play.purchase();
  const state = resolveGooglePlaySubscriptionState({purchase, productIdToPlan: {"play.creator.month": "creator"}, nowEpochSeconds: play.NOW/1000});
  const prepared = await store.prepare({uid: "A", packageName: play.PACKAGE, purchaseToken: play.TOKEN, purchase, state});
  const results = await Promise.allSettled([a.store.apply({uid: "A", state: apple.receipt()}), store.apply(prepared)]);
  assert.equal(results.filter(result => result.status === "fulfilled").length, 1);
  const user = (await db.doc("users/A").get()).data(), canonical = (await db.doc("users/A/entitlements/ai").get()).data();
  assert.equal(user.aiSubscriptionProvider, canonical.provider);
});
test("new Play admission can hand over from an explicitly closed Apple period", async () => {
  await db.doc("users/A").update({aiSubscriptionProvider: "app_store", aiSubscriptionStatus: "expired", aiSubscriptionCurrentPeriodEndEpochSeconds: 1});
  await db.doc("users/A/entitlements/ai").set({provider: "app_store", status: "expired", periodEndEpochSeconds: 1});
  await db.doc("aiSubscriptionPurchaseGates/A").set(play.initial()["aiSubscriptionPurchaseGates/A"]);
  await db.doc(`playSubscriptionAccounts/${play.accountHash("A")}`).set({uid: "A", schemaVersion: 1});
  const store = createGooglePlayNativeStore({...play.deps(db).deps, ...lifecycle}), purchase = play.purchase();
  const state = resolveGooglePlaySubscriptionState({purchase, productIdToPlan: {"play.creator.month": "creator"}, nowEpochSeconds: play.NOW/1000});
  await store.apply(await store.prepare({uid: "A", packageName: play.PACKAGE, purchaseToken: play.TOKEN, purchase, state}));
  assert.equal((await db.doc("users/A/entitlements/ai").get()).data().provider, "play_store");
});
test("same Google financial result repairs its matching reserved admission without resetting custom limits", async () => {
  for (const [p, value] of Object.entries(play.initial())) await db.doc(p).set(value);
  const store = createGooglePlayNativeStore({...play.deps(db).deps, ...lifecycle}), purchase = play.purchase();
  const state = resolveGooglePlaySubscriptionState({purchase, productIdToPlan: {"play.creator.month": "creator"}, nowEpochSeconds: play.NOW/1000});
  const input = {uid: "A", packageName: play.PACKAGE, purchaseToken: play.TOKEN, purchase, state};
  await store.apply(await store.prepare(input));
  await db.doc("users/A").update({aiTextRequestsPerDay: 7});
  await db.doc("aiSubscriptionPurchaseGates/A").update({status: "reserved"});
  await store.apply(await store.prepare(input));
  assert.equal((await db.doc("aiSubscriptionPurchaseGates/A").get()).data().status, "confirmed");
  assert.equal((await db.doc("users/A").get()).data().aiTextRequestsPerDay, 7);
});
async function seedMerch() {
  await db.doc("orders/order1").set(merch.order({inventoryReservations: [{productId: "shirt", quantity: 1}]}));
  await db.doc("orderFinancials/order1").set({orderOwnerUid: "A", paymentStatus: "pending", privateCost: 20});
  await db.doc("merchandise/shirt").set({stockQuantity: 9});
  return merch.reconciler(db);
}
test("paid/expired race leaves either consumed stock or a private/public payment-review state, never oversells", async () => {
  const apply = await seedMerch(); await Promise.all([apply(merch.event()), apply(merch.event("checkout.session.expired"))]);
  const order = (await db.doc("orders/order1").get()).data(), financial = (await db.doc("orderFinancials/order1").get()).data();
  assert.equal(order.paymentStatus, financial.paymentStatus); assert.equal(order.privateCost, undefined);
  assert.equal((await db.doc("merchandise/shirt").get()).data().stockQuantity, order.paymentStatus === "confirmed" ? 9 : 10);
  assert.ok(["confirmed", "inventory_review_required"].includes(order.paymentStatus));
});
test("parallel expiration retries release exactly one reservation", async () => {
  const apply = await seedMerch(); await Promise.all(Array.from({length: 5}, () => apply(merch.event("checkout.session.expired"))));
  assert.equal((await db.doc("merchandise/shirt").get()).data().stockQuantity, 10);
  assert.equal((await db.doc("orderFinancials/order1").get()).data().paymentStatus, "expired");
});
test("parallel unpaid completion cannot regress a confirmed checkout", async () => {
  const apply = await seedMerch();
  await Promise.all([apply(merch.event()), apply(merch.event("checkout.session.completed", {payment_status: "unpaid"}))]);
  const order = (await db.doc("orders/order1").get()).data();
  assert.equal(order.paymentStatus, "confirmed"); assert.equal(order.stripeCheckoutStatus, "complete");
});
async function seedStripe() {
  for (const [p, value] of Object.entries(stripe.initial())) await db.doc(p).set(value);
  return stripe.fixture(db, lifecycle);
}
test("parallel Stripe subscription callbacks settle profile/canonical/admission and record one event", async () => {
  const f = await seedStripe(); await Promise.all(Array.from({length: 5}, () => f.apply(stripe.input())));
  assert.equal((await db.doc("users/A").get()).data().aiSubscriptionStatus, "active");
  assert.equal((await db.doc("users/A/entitlements/ai").get()).data().status, "active");
  assert.equal((await db.doc("aiSubscriptionPurchaseGates/A").get()).data().status, "confirmed");
  assert.equal((await db.collection("users/A/entitlementEvents").get()).size, 1);
});
test("unpaid/paid Stripe subscription race never leaves a paid purchase in checkout_pending", async () => {
  const f = await seedStripe();
  await Promise.all([f.apply(stripe.input()), f.apply(stripe.input({id: "evt_local_unpaid", paid: false}))]);
  assert.equal((await db.doc("users/A").get()).data().aiSubscriptionStatus, "active");
  assert.equal((await db.doc("users/A/entitlements/ai").get()).data().status, "active");
});
test("invalid Stripe canonical write rolls back profile and admission changes", async () => {
  await seedStripe(); const f = stripe.fixture(db, {...lifecycle, canonicalPayload: (state, meta) => ({...state, ...meta, invalid: undefined})});
  await assert.rejects(f.apply(stripe.input()));
  assert.equal((await db.doc("users/A").get()).data().quotaPlan, "free");
  assert.equal((await db.doc("aiSubscriptionPurchaseGates/A").get()).data().status, "reserved");
});
test("late Stripe event cannot overwrite an active Apple account and leaves a private review instead", async () => {
  await a.store.apply({uid: "A", state: apple.receipt()});
  const f = stripe.fixture(db, lifecycle);
  assert.equal((await f.apply(stripe.input())).reviewRequired, true);
  assert.equal((await db.doc("users/A/entitlements/ai").get()).data().provider, "app_store");
  assert.equal((await db.collection("aiSubscriptionReview").get()).size, 1);
});
