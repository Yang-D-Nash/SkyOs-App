"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const fs = require("node:fs"), path = require("node:path");
const {initializeTestEnvironment, assertFails, assertSucceeds} = require("@firebase/rules-unit-testing");
const {doc, updateDoc, getDoc, Timestamp} = require("firebase/firestore");
const admin = require("firebase-admin");
const {createManagedUserSettingsHandler} = require("../src/security/managed-user-settings");
const {readAccountWriteLifecycle, recordAccountWriteLifecycle} = require("../src/security/account-commerce-lifecycle");
const {OWNER_EMAIL} = require("../src/security/constants");
let environment, app, db;
const actor = {uid: "owner", token: {email: OWNER_EMAIL}};
const payload = (limit = 40) => ({uid: "target", role: "admin", expectedRevision: 0, settings: {
  quotaPlan: "internal_team", aiAccessEnabled: true, aiTextRequestsPerDay: limit,
  aiVisualRequestsPerDay: 5, aiAgentRequestsPerDay: 20, aiHistoryRetentionDays: 7,
  canManageMusicCatalog: true, canManageVideoCatalog: false, canModerateProfiles: false,
}});
function handler(setClaims = async () => {}) {
  return createManagedUserSettingsHandler({db, auth: {getUser: async uid => ({uid, email: "target@example.invalid"}),
    setCustomUserClaims: setClaims}, serverTimestamp: () => admin.firestore.FieldValue.serverTimestamp(),
  readLifecycle: readAccountWriteLifecycle, recordLifecycle: recordAccountWriteLifecycle});
}
test.before(async () => {
  assert.equal(process.env.FIRESTORE_EMULATOR_HOST, "127.0.0.1:8189", "Local emulator required, no production fallback");
  app = admin.initializeApp({projectId: "demo-skydown-managed"}); db = admin.firestore(app);
  environment = await initializeTestEnvironment({projectId: "demo-skydown-managed", firestore: {
    host: "127.0.0.1", port: 8189, rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8"),
  }});
});
test.beforeEach(async () => {
  await environment.clearFirestore();
  await db.doc("users/target").set({email: "target@example.invalid", username: "Target", registrationDateEpochMillis: 1,
    role: "user", isAdmin: false, quotaPlan: "free", aiAccessEnabled: true, aiConsentGiven: true,
    aiConsentUpdatedAt: admin.firestore.Timestamp.now(), aiTextRequestsPerDay: 3, aiVisualRequestsPerDay: 1,
    aiAgentRequestsPerDay: 2, aiHistoryRetentionDays: 3, canManageMusicCatalog: false,
    canManageVideoCatalog: false, canModerateProfiles: false});
  await db.doc("system/runtimeConfig").set({userWritesEnabled: true, lockdown: false});
});
test.after(async () => { if (environment) await environment.cleanup(); if (app) await app.delete(); });
test("real Firestore transactions reject concurrent stale intents without mixing role/limits", async () => {
  const call = handler();
  const results = await Promise.allSettled([call({actor, data: payload(40)}), call({actor, data: payload(50)})]);
  assert.equal(results.filter(item => item.status === "fulfilled").length, 1);
  const row = (await db.doc("users/target").get()).data();
  assert.equal(row.role, "admin"); assert.equal(row.managedSettingsRevision, 1);
  assert.equal(row.managedRoleSyncStatus, "synced"); assert.ok([40, 50].includes(row.aiTextRequestsPerDay));
});
test("unknown Auth outcome remains durably blocked in real Firestore", async () => {
  await assert.rejects(handler(async () => { throw Error("simulated Auth failure"); })({actor, data: payload()}),
      e => e.details.profileCommitted === true);
  let row = (await db.doc("users/target").get()).data();
  assert.equal(row.role, "admin"); assert.equal(row.aiTextRequestsPerDay, 40); assert.equal(row.managedRoleSyncStatus, "pending");
  await assert.rejects(handler()({actor, data: payload()}), e => e.details.projectionBlocked === true);
  row = (await db.doc("users/target").get()).data();
  assert.equal(row.managedSettingsRevision, 1); assert.equal(row.managedRoleSyncStatus, "pending");
  assert.equal((await db.doc("managedRoleProjections/target").get()).data().state, "uncertain");
});
test("identical concurrent calls have one provider dispatch and private fence denies client IO", {timeout: 15000}, async () => {
  let release, entered, calls = 0;
  const waiting = new Promise(resolve => { entered = resolve; });
  const gate = new Promise(resolve => { release = resolve; });
  const call = handler(async () => { calls++; entered(); await gate; });
  const first = call({actor, data: payload()}); await waiting;
  try {
    await assert.rejects(call({actor, data: payload()}), e => e.details.projectionBlocked === true);
    assert.equal(calls, 1);
    const owner = environment.authenticatedContext("owner", {email: OWNER_EMAIL, email_verified: true, role: "owner"}).firestore();
    await assertFails(getDoc(doc(owner, "managedRoleProjections/target")));
    await assertFails(updateDoc(doc(owner, "managedRoleProjections/target"), {state: "complete"}));
  } finally { release(); }
  await first;
  assert.equal((await db.doc("managedRoleProjections/target").get()).data().state, "complete");
});
test("managed role and sync markers cannot be overwritten by clients, including owner", async () => {
  await handler()({actor, data: payload()});
  const owner = environment.authenticatedContext("owner", {role: "owner", email: OWNER_EMAIL}).firestore();
  await assertFails(updateDoc(doc(owner, "users/target"), {role: "user", isAdmin: false}));
  await assertFails(updateDoc(doc(owner, "users/target"), {aiTextRequestsPerDay: 100}));
  await assertFails(updateDoc(doc(owner, "users/target"), {managedRoleSyncStatus: "synced", managedSettingsRevision: 9}));
});
test("pending role projection cannot grant Firestore admin access even with admin token", async () => {
  await db.doc("users/other").set({username: "Other"});
  let release, entered;
  const waiting = new Promise(resolve => { entered = resolve; });
  const gate = new Promise(resolve => { release = resolve; });
  const operation = handler(async () => { entered(); await gate; })({actor, data: payload()});
  await waiting;
  const target = environment.authenticatedContext("target", {role: "admin"}).firestore();
  try { await assertFails(getDoc(doc(target, "users/other"))); }
  finally { release(); }
  await operation;
  await assertSucceeds(getDoc(doc(target, "users/other")));
});
test("self profile and consent updates still work but cannot forge management metadata", async () => {
  await handler()({actor, data: payload()});
  const self = environment.authenticatedContext("target", {role: "admin"}).firestore();
  await assertSucceeds(updateDoc(doc(self, "users/target"), {username: "New name"}));
  await assertSucceeds(updateDoc(doc(self, "users/target"), {aiConsentGiven: false, aiAccessEnabled: false, aiConsentUpdatedAt: Timestamp.now()}));
  await assertFails(updateDoc(doc(self, "users/target"), {managedRoleOperation: "forged"}));
});
test("canonical entitlement cancellation racing role completion safely limits free quota", async () => {
  await db.doc("users/target/entitlements/ai").set({plan: "studio", status: "active", periodEndEpochSeconds: Date.now() / 1000 + 3600});
  let release, entered;
  const waiting = new Promise(resolve => { entered = resolve; });
  const gate = new Promise(resolve => { release = resolve; });
  const data = payload(); data.settings.quotaPlan = "studio";
  const operation = handler(async () => { entered(); await gate; })({actor, data});
  await waiting;
  await db.doc("users/target/entitlements/ai").update({status: "canceled"});
  release(); await assert.rejects(operation, e => e.details.entitlementChanged === true && e.details.claimsSynced === true);
  const profile = (await db.doc("users/target").get()).data();
  assert.equal(profile.quotaPlan, "free"); assert.equal(profile.aiTextRequestsPerDay, 30);
  assert.equal(profile.managedRoleSyncStatus, "synced");
});
test("actor deletion between profile commit and completion prevents final acknowledgment", async () => {
  let release, entered;
  const waiting = new Promise(resolve => { entered = resolve; });
  const gate = new Promise(resolve => { release = resolve; });
  const operation = handler(async () => { entered(); await gate; })({actor, data: payload()});
  await waiting;
  await db.doc("accountCommerceLifecycle/owner").set({status: "deleting"});
  release(); await assert.rejects(operation, e => e.details.claimsPending === true);
  assert.equal((await db.doc("users/target").get()).data().managedRoleSyncStatus, "pending");
});
