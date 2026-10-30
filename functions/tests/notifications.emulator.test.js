"use strict";
const test = require("node:test"), assert = require("node:assert/strict"), fs = require("node:fs"), path = require("node:path");
const admin = require("firebase-admin");
const {HttpsError} = require("firebase-functions/v2/https");
const {initializeTestEnvironment, assertFails} = require("@firebase/rules-unit-testing");
const {doc, getDoc, setDoc} = require("firebase/firestore");
const {createNotificationAPI} = require("../src/notifications/api");
const {createNotificationAccess} = require("../src/notifications/access");
const {createNotificationEvents} = require("../src/notifications/events");
const {createNotificationDispatch} = require("../src/notifications/dispatch");
const {createNotificationPurger} = require("../src/notifications/cleanup");
const {filterLegacyPushEntries} = require("../src/notifications/legacy-token-filter");
const {readAccountWriteLifecycle, recordAccountWriteLifecycle} = require("../src/security/account-commerce-lifecycle");
const p = require("../src/notifications/policy");
const projectId = "demo-skydown-notifications", clock = 1793358000000;
const token = "local-token-never-a-real-provider-token";
let db, environment, app, access, api, sends, dispatch, events;
const call = (action, values = {}, uid = "alice") => ({auth: uid ? {uid, token: {}} : null, app: {appId: "local"}, data: {action, uid, ...values}});
const registration = (generation = 1, extra = {}) => ({token, installation: "local-installation", platform: "ios", generation, ...extra});
async function seedChat() {
  await db.doc("directChats/chat1").set({members: ["alice", "bob"], status: "active", requestedBy: "bob", updatedAt: clock});
  for (const uid of ["alice", "bob"]) await db.doc(`directChatAccounts/${uid}`).set({name: `Private ${uid}`, handle: `${uid}_22`});
}
async function seedJob(id = "1") {
  const item = p.event("alice", "chat_message", "chat1", id, clock);
  const ref = db.doc(`notificationDispatch/${item.id}`);
  await ref.set({...item, status: "queued", expiresAt: clock + 3600000}); return ref;
}
test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(localhost|127\.0\.0\.1):\d+$/, "Never use a live Firestore");
  environment = await initializeTestEnvironment({projectId, firestore: {rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
  app = admin.initializeApp({projectId}, "notification-local-tests"); db = app.firestore();
});
test.beforeEach(async () => {
  await environment.clearFirestore(); process.env.NOTIFICATIONS_V1_ENABLED = "true"; sends = [];
  access = createNotificationAccess({firestore: db, accountEnabled: async uid => ["alice", "bob"].includes(uid)});
  api = createNotificationAPI({firestore: db, HttpsError, access, readAccountWriteLifecycle, recordAccountWriteLifecycle, now: () => clock});
  events = createNotificationEvents({firestore: db, access, now: () => clock});
  dispatch = createNotificationDispatch({firestore: db, access, now: () => clock, messaging: {send: async value => { sends.push(value); return "local-accepted"; }}});
  await db.doc("system/runtimeConfig").set({notificationsV1: {enabled: true, chats: true, orders: true, support: true, globalDaily: 5, userDaily: 3}});
  await db.doc("notificationPreferences/alice").set({chats: true, orders: true, support: true, revision: 1});
  await seedChat();
});
test.after(async () => { delete process.env.NOTIFICATIONS_V1_ENABLED; await environment.cleanup(); await app.delete(); });

test("App Check, account context and anonymous access fail closed", async () => {
  await assert.rejects(api({...call("load"), app: null}), e => e.code === "failed-precondition");
  await assert.rejects(api(call("load", {}, null)), e => e.code === "unauthenticated");
  await assert.rejects(api(call("load", {uid: "bob"})), e => e.code === "permission-denied");
});
test("registration, post-logout revoke and stale register cannot restore an old binding", async () => {
  await api(call("register", registration(1)));
  await api(call("revoke", {...registration(2), uid: "alice"}, null));
  await assert.rejects(api(call("register", registration(1))), e => e.code === "aborted");
  await api(call("register", registration(3), "bob"));
  await api(call("revoke", {...registration(2), uid: "alice"}, null));
  assert.equal((await db.doc(`notificationDevices/${p.hash(token)}`).get()).data().uid, "bob");
});
test("token rotation removes old token; a fourth active device is rejected", async () => {
  await api(call("register", registration(1)));
  await api(call("register", registration(2, {token: token + "-rotated"})));
  assert.equal((await db.doc(`notificationDevices/${p.hash(token)}`).get()).data().revoked, true);
  for (const n of [2, 3]) await api(call("register", registration(1, {installation: `installation-${n}`, token: token + n})));
  await assert.rejects(api(call("register", registration(1, {installation: "installation-4", token: token + "4"}))), e => e.code === "resource-exhausted");
});
test("foreign event resolution and direct document reads/writes are rejected", async () => {
  const item = p.event("bob", "chat_message", "chat1", "1", clock);
  await db.doc(`notificationInbox/bob/items/${item.id}`).set(item);
  await assert.rejects(api(call("resolve", {eventId: item.id})), e => e.code === "not-found");
  const client = environment.authenticatedContext("alice").firestore();
  await assertFails(getDoc(doc(client, `notificationInbox/bob/items/${item.id}`)));
  await assertFails(setDoc(doc(client, "notificationDevices/fake"), {uid: "alice"}));
});
test("legacy reminder tokens cannot bypass new logout or account ownership", async () => {
  const rows = [{tokenId: "old", token, platform: "ios"}];
  assert.equal((await filterLegacyPushEntries({firestore: db, uid: "alice", entries: rows, now: () => clock})).length, 1);
  await api(call("register", registration()));
  await api(call("revoke", {...registration(2), uid: "alice"}, null));
  assert.equal((await filterLegacyPushEntries({firestore: db, uid: "alice", entries: rows, now: () => clock})).length, 0);
  await api(call("register", registration(3), "bob"));
  assert.equal((await filterLegacyPushEntries({firestore: db, uid: "alice", entries: rows, now: () => clock})).length, 0);
  assert.equal((await filterLegacyPushEntries({firestore: db, uid: "bob", entries: rows, now: () => clock})).length, 1);
});
test("preference revisions prevent lost concurrent updates", async () => {
  const values = {revision: 1, preferences: {chats: false, orders: true, support: false}};
  const results = await Promise.allSettled([api(call("save", values)), api(call("save", values))]);
  assert.equal(results.filter(x => x.status === "fulfilled").length, 1);
});
test("pagination handles identical millisecond timestamps without skipping", async () => {
  const batch = db.batch();
  for (let n = 0; n < 41; n++) { const item = p.event("alice", "chat_message", "chat1", String(n), clock); batch.set(db.doc(`notificationInbox/alice/items/${item.id}`), item); }
  await batch.commit();
  const first = await api(call("load")), second = await api(call("load", {before: first.before}));
  assert.equal(first.items.length, 30); assert.equal(second.items.length, 11);
  assert.equal(new Set([...first.items, ...second.items].map(x => x.id)).size, 41);
});
test("replayed source events create one inbox item and one dispatch job", async () => {
  const data = {params: {chatId: "chat1", messageId: "bob_send1"}, data: {data: () => ({sender: "bob", text: "Private body"})}};
  await Promise.all([events.chatMessage(data), events.chatMessage(data)]);
  assert.equal((await db.collection("notificationInbox/alice/items").get()).size, 1);
  assert.equal((await db.collection("notificationDispatch").get()).size, 1);
});
test("disabled rollout creates no jobs, sends no provider requests", async () => {
  delete process.env.NOTIFICATIONS_V1_ENABLED;
  await events.chatMessage({params: {chatId: "chat1", messageId: "1"}, data: {data: () => ({sender: "bob"})}});
  const ref = await seedJob(); await dispatch({data: {ref}});
  assert.equal(sends.length, 0); assert.equal((await ref.get()).data().status, "queued");
});
test("parallel duplicate workers claim once and payload contains no private text", async () => {
  await api(call("register", registration())); const ref = await seedJob();
  await Promise.all([dispatch({data: {ref}}), dispatch({data: {ref}})]);
  assert.equal(sends.length, 1); assert.equal((await ref.get()).data().status, "provider_accepted");
  assert.equal(sends[0].notification.body, "Es gibt Neuigkeiten in deiner App.");
  assert.equal(JSON.stringify(sends[0]).includes("Private alice"), false);
});
test("global final slot cannot be reserved by two parallel jobs", async () => {
  await api(call("register", registration()));
  await db.doc("system/runtimeConfig").update({"notificationsV1.globalDaily": 1});
  const refs = await Promise.all([seedJob("1"), seedJob("2")]);
  await Promise.all(refs.map(ref => dispatch({data: {ref}})));
  assert.equal(sends.length, 1);
});
test("block, deletion and muted category suppress provider dispatch", async () => {
  await api(call("register", registration()));
  await db.doc("directChats/chat1").update({status: "blocked"});
  await dispatch({data: {ref: await seedJob("1")}});
  await db.doc("directChats/chat1").update({status: "active"});
  await db.doc("accountCommerceLifecycle/bob").set({status: "deleting"});
  await dispatch({data: {ref: await seedJob("2")}});
  await db.doc("notificationPreferences/alice").update({chats: false});
  await dispatch({data: {ref: await seedJob("3")}});
  assert.equal(sends.length, 0);
});
test("provider timeout is parked without automatic retry", async () => {
  await api(call("register", registration())); const ref = await seedJob(); let attempts = 0;
  const worker = createNotificationDispatch({firestore: db, access, now: () => clock, messaging: {send: async () => { attempts++; throw new Error("local timeout"); }}});
  await worker({data: {ref}}); await worker({data: {ref}});
  assert.equal(attempts, 1); assert.equal((await ref.get()).data().status, "delivery_unknown");
});
test("verified payment creates a separate event without changing the order or sending mail", async () => {
  await db.doc("orders/order1").set({orderOwnerUid: "alice", paymentStatus: "confirmed", fulfillmentStatus: "manual_preparing"});
  const before = {paymentStatus: "pending", fulfillmentStatus: "manual_preparing"};
  const after = (await db.doc("orders/order1").get()).data();
  await events.order({id: "paid-event", time: new Date(clock - 1000).toISOString(), params: {orderId: "order1"},
    data: {before: {data: () => before}, after: {data: () => after}}});
  const rows = await db.collection("notificationInbox/alice/items").get();
  assert.equal(rows.size, 1); assert.equal(rows.docs[0].data().kind, "order_paid");
  assert.equal(rows.docs[0].data().createdAt, clock - 1000);
  assert.equal((await db.collection("orderCustomerNotifications").get()).size, 0);
});
test("completed order event is deduplicated, stage-bound and not a delivery confirmation", async () => {
  const after = {orderOwnerUid: "alice", paymentStatus: "confirmed", fulfillmentStatus: "manual_completed", trackingNumber: "LOCAL-TRACK"};
  await db.doc("orders/order1").set(after);
  const event = {id: "completion1", time: new Date(clock).toISOString(), params: {orderId: "order1"},
    data: {before: {data: () => ({...after, fulfillmentStatus: "manual_shipped"})}, after: {data: () => after}}};
  await events.order(event); await events.order(event);
  const rows = await db.collection("notificationInbox/alice/items").get();
  assert.equal(rows.size, 1);
  const item = rows.docs[0].data();
  assert.equal(item.kind, "order_completed"); assert.match(item.body, /kein Zustellnachweis/);
  assert.equal(await access.deliverable(item), true);
  assert.equal(await access.deliverable(p.event("alice", "order_shipped", "order1", "old", clock)), false);
  await db.doc("orders/order1").update({refunded: true});
  assert.equal(await access.deliverable(item), false);
  assert.equal((await db.doc("orders/order1").get()).data().paymentStatus, "confirmed");
  assert.equal(sends.length, 0);
});
test("unavailable own target can be acknowledged without navigation; foreign acknowledgement fails", async () => {
  const item = p.event("alice", "chat_message", "removed-chat", "old", clock);
  const ref = db.doc(`notificationInbox/alice/items/${item.id}`); await ref.set(item);
  await assert.rejects(api(call("resolve", {eventId: item.id})), e => e.code === "not-found");
  await assert.rejects(api(call("read", {eventId: item.id}, "bob")), e => e.code === "not-found");
  assert.equal((await ref.get()).data().read, false);
  await api(call("read", {eventId: item.id}));
  const saved = await ref.get();
  await api(call("read", {eventId: item.id}));
  const repeated = await ref.get();
  assert.equal(repeated.data().read, true); assert.equal(repeated.updateTime.isEqual(saved.updateTime), true);
  assert.equal((await db.collection("notificationDispatch").get()).size, 0);
});
test("support notifications resolve the specific request without private staff metadata", async () => {
  await db.doc("supportRequests/ticket1").set({requester: "alice", title: "Frage", body: "Eigene Frage", status: "in_progress",
    assignedTo: "private-admin", revision: 2, createdAt: clock});
  await events.supportMessage({params: {requestId: "ticket1", messageId: "reply1"}, data: {data: () => ({sender: "bob", text: "Antwort", sentAt: clock})}});
  const rows = await db.collection("notificationInbox/alice/items").get();
  assert.equal(rows.size, 1);
  const response = await api(call("resolve", {eventId: rows.docs[0].id}));
  assert.equal(response.target.support.id, "ticket1");
  assert.equal(JSON.stringify(response).includes("private-admin"), false);
});
test("superseded fulfillment or refunded orders cannot produce stale provider notifications", async () => {
  await db.doc("orders/order1").set({orderOwnerUid: "alice", paymentStatus: "confirmed", fulfillmentStatus: "manual_shipped"});
  assert.equal(await access.deliverable(p.event("alice", "order_preparing", "order1", "1", clock)), false);
  assert.equal(await access.deliverable(p.event("alice", "order_shipped", "order1", "1", clock)), true);
  await db.doc("orders/order1").update({refunded: true});
  assert.equal(await access.deliverable(p.event("alice", "order_shipped", "order1", "1", clock)), false);
});
test("revocation during account deletion does not recreate installation tombstones", async () => {
  await api(call("register", registration()));
  await db.doc("accountCommerceLifecycle/alice").set({status: "deleting", operationId: "delete1"});
  await createNotificationPurger({firestore: db, HttpsError, now: () => clock})({uid: "alice", operationId: "delete1"});
  await api(call("revoke", {...registration(2), uid: "alice"}, null));
  assert.equal((await db.doc("notificationInstallations/local-installation").get()).exists, false);
});
test("notification cleanup requires the current deletion operation and preserves other users", async () => {
  const item = p.event("alice", "chat_message", "chat1", "1", clock);
  await db.doc(`notificationInbox/alice/items/${item.id}`).set(item);
  await api(call("register", registration()));
  const purge = createNotificationPurger({firestore: db, HttpsError, now: () => clock});
  await assert.rejects(purge({uid: "alice", operationId: "missing"}));
  await db.doc("accountCommerceLifecycle/alice").set({status: "deleting", operationId: "delete1"});
  await purge({uid: "alice", operationId: "delete1"});
  assert.equal((await db.collection("notificationInbox/alice/items").get()).size, 0);
  assert.equal((await db.doc(`notificationDevices/${p.hash(token)}`).get()).exists, false);
  assert.equal((await db.doc("directChatAccounts/bob").get()).exists, true);
});
