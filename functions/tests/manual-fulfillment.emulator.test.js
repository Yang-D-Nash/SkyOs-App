"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const fs = require("node:fs"), path = require("node:path");
const admin = require("firebase-admin");
const {HttpsError} = require("firebase-functions/v2/https");
const {initializeTestEnvironment, assertFails} = require("@firebase/rules-unit-testing");
const {doc, getDoc, updateDoc, onSnapshot} = require("firebase/firestore");
const {createManualFulfillmentHandler} = require("../src/payments/manual-fulfillment-handler");
const {readAccountWriteLifecycle, recordAccountWriteLifecycle} = require("../src/security/account-commerce-lifecycle");
const {createNotificationEvents} = require("../src/notifications/events");
const {createNotificationAccess} = require("../src/notifications/access");
let environment, app, db, save;
const request = (patch = {}) => ({auth: {uid: "owner", token: {owner: true}}, app: {appId: "local"}, data: {
  orderId: "order1", expectedRevision: 0, status: "preparing", supplierReference: "", trackingNumber: "", trackingURL: "",
  currency: "EUR", productionMinor: null, shippingMinor: null, otherMinor: null, ...patch}});
test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(localhost|127\.0\.0\.1):\d+$/);
  environment = await initializeTestEnvironment({projectId: "demo-skydown-fulfillment", firestore: {
    rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
  app = admin.initializeApp({projectId: "demo-skydown-fulfillment"}, "manual-fulfillment-tests"); db = app.firestore();
  save = createManualFulfillmentHandler({firestore: db, HttpsError,
    serverTimestamp: () => admin.firestore.FieldValue.serverTimestamp(), readAccountWriteLifecycle, recordAccountWriteLifecycle,
    assertCallableSecurity: async req => { if (!req.app) throw new HttpsError("permission-denied", "local app required"); },
    assertOwner: async auth => { if (auth?.token?.owner !== true) throw new HttpsError("permission-denied", "local owner required"); },
    getRuntimeConfig: async () => ({lockdown: false, userWritesEnabled: true})});
});
test.beforeEach(async () => {
  await environment.clearFirestore();
  await db.doc("orders/order1").set({orderOwnerUid: "customer", fulfillmentProvider: "manual", fulfillmentStatus: "manual_preparing",
    paymentStatus: "confirmed", trackingNumber: "", trackingURL: "", shippingCarrier: "", isCompleted: false});
});
test.after(async () => { delete process.env.NOTIFICATIONS_V1_ENABLED; await environment.cleanup(); await app.delete(); });
test("private cost updates do not mutate public order or publish supplier reference", async () => {
  const before = (await db.doc("orders/order1").get()).updateTime.toMillis();
  await save(request({productionMinor: 1900, supplierReference: "PRIVATE-POD"}));
  const order = await db.doc("orders/order1").get();
  assert.equal(order.updateTime.toMillis(), before);
  assert.equal(order.data().productionMinor, undefined); assert.equal(order.data().supplierReference, undefined);
  assert.equal((await db.doc("manualMerchFulfillment/order1").get()).data().productionMinor, 1900);
});
test("saved production and shipping update public tracking and actual modification timestamp", async () => {
  await save(request({status: "ordered", supplierReference: "POD-1"}));
  await save(request({expectedRevision: 1, status: "shipped", supplierReference: "POD-1", shippingCarrier: "dhl", trackingNumber: "TRACK-1"}));
  const value = (await db.doc("orders/order1").get()).data();
  assert.equal(value.fulfillmentStatus, "manual_shipped"); assert.equal(value.trackingNumber, "TRACK-1");
  assert.equal(value.shippingCarrier, "dhl"); assert.ok(value.fulfillmentUpdatedAt.toMillis() > 0);
});
test("customer receives saved shipping live, cannot edit order or read private fulfillment", async () => {
  const client = environment.authenticatedContext("customer").firestore();
  let unsubscribe = () => {}, timer;
  const live = new Promise((resolve, reject) => {
    timer = setTimeout(() => reject(new Error("Local shipping listener timed out")), 8000);
    unsubscribe = onSnapshot(doc(client, "orders/order1"), snapshot => {
      const value = snapshot.data();
      if (value?.fulfillmentStatus === "manual_shipped" && value.trackingNumber === "LIVE-TRACK") resolve(value);
    }, reject);
  });
  try {
    await save(request({status: "ordered", supplierReference: "POD-LIVE"}));
    await save(request({expectedRevision: 1, status: "shipped", supplierReference: "POD-LIVE", trackingNumber: "LIVE-TRACK", shippingCarrier: "dhl"}));
    const value = await live;
    assert.equal(value.shippingCarrier, "dhl"); assert.equal(value.productionMinor, undefined);
    await assertFails(updateDoc(doc(client, "orders/order1"), {fulfillmentStatus: "manual_completed"}));
    await assertFails(getDoc(doc(client, "manualMerchFulfillment/order1")));
    await assertFails(getDoc(doc(environment.authenticatedContext("other-customer").firestore(), "orders/order1")));
  } finally { clearTimeout(timer); unsubscribe(); }
});
test("parallel owner edits cannot overwrite a saved revision", async () => {
  const results = await Promise.allSettled([save(request({supplierReference: "one"})), save(request({supplierReference: "two"}))]);
  assert.equal(results.filter(row => row.status === "fulfilled").length, 1);
  assert.equal((await db.collection("manualMerchFulfillment/order1/history").get()).size, 1);
});
test("non-owner, unpaid, illegal transition and missing tracking do not change order", async () => {
  await assert.rejects(save({...request(), auth: {uid: "customer", token: {}}}));
  await assert.rejects(save(request({status: "shipped", supplierReference: "POD-1", trackingNumber: "123"})));
  await db.doc("orders/order1").update({paymentStatus: "pending"});
  await assert.rejects(save(request({status: "ordered", supplierReference: "POD-1"})));
  assert.equal((await db.doc("manualMerchFulfillment/order1").get()).exists, false);
  await db.doc("orders/order1").update({paymentStatus: "confirmed"});
  await save(request({status: "ordered", supplierReference: "POD-1"}));
  await assert.rejects(save(request({expectedRevision: 1, status: "shipped", supplierReference: "POD-1"})));
  assert.equal((await db.doc("orders/order1").get()).data().fulfillmentStatus, "manual_ordered");
});
test("old clients preserve a previously saved carrier rather than clearing it", async () => {
  await save(request({shippingCarrier: "dhl"}));
  await save(request({expectedRevision: 1, productionMinor: 1500}));
  assert.equal((await db.doc("manualMerchFulfillment/order1").get()).data().shippingCarrier, "dhl");
});
test("tracking correction creates one distinct customer event without sending or changing payment", async () => {
  const before = {orderOwnerUid: "customer", paymentStatus: "confirmed", fulfillmentStatus: "manual_shipped", trackingNumber: "old"};
  const after = {...before, trackingNumber: "new", shippingCarrier: "dhl"};
  await db.doc("orders/order1").set(after);
  await db.doc("system/runtimeConfig").set({notificationsV1: {enabled: true}}); process.env.NOTIFICATIONS_V1_ENABLED = "true";
  const access = createNotificationAccess({firestore: db, accountEnabled: async () => true});
  const events = createNotificationEvents({firestore: db, access});
  const event = {id: "correction-1", params: {orderId: "order1"}, data: {before: {data: () => before}, after: {data: () => after}}};
  await events.order(event); await events.order(event);
  const rows = await db.collection("notificationInbox/customer/items").get();
  assert.equal(rows.size, 1); assert.equal(rows.docs[0].data().kind, "order_tracking_updated");
  assert.equal((await db.doc("orders/order1").get()).data().paymentStatus, "confirmed");
});
