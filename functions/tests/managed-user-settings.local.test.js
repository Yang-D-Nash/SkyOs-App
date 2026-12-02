"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const {createManagedUserSettingsHandler} = require("../src/security/managed-user-settings");
const {OWNER_EMAIL} = require("../src/security/constants");
const {memoryFirestore} = require("./helpers/chat-memory-firestore");

const settings = () => ({quotaPlan: "internal_team", aiAccessEnabled: true,
  aiTextRequestsPerDay: 40, aiVisualRequestsPerDay: 5, aiAgentRequestsPerDay: 20,
  aiHistoryRetentionDays: 7, canManageMusicCatalog: true, canManageVideoCatalog: false, canModerateProfiles: true});
function fixture() {
  const db = memoryFirestore({"users/target": {role: "user", quotaPlan: "free", aiTextRequestsPerDay: 3, unrelated: "keep"}});
  db.doc = path => { const parts = path.split("/"); return db.collection(parts.slice(0, -1).join("/")).doc(parts.at(-1)); };
  let failTransaction = 0, transactionCount = 0, failClaims = false, holdClaims = null, accountEmail = "target@example.invalid";
  const transaction = db.runTransaction;
  // Serial local scheduler, not a Firestore concurrency/emulator proof.
  let queue = Promise.resolve();
  db.runTransaction = body => {
    const run = queue.then(() => transaction(async tx => {
      transactionCount++;
      const result = await body(tx);
      if (transactionCount === failTransaction) throw new Error("commit rejected");
      return result;
    }));
    queue = run.catch(() => {}); return run;
  };
  const claims = [];
  const handler = createManagedUserSettingsHandler({db, auth: {
    getUser: async uid => ({uid, email: accountEmail, customClaims: {unrelated: true}}),
    setCustomUserClaims: async (uid, values) => {
      claims.push({uid, values});
      if (holdClaims) await holdClaims;
      if (failClaims) throw new Error("claims unavailable");
    },
  }, serverTimestamp: () => "test-time",
  readLifecycle: async (tx, database, uid) => {
    const ref = database.doc(`lifecycle/${uid}`), snap = await tx.get(ref);
    if (snap.data()?.status === "deleting") throw new Error("account deleting");
    return ref;
  }, recordLifecycle: (tx, ref) => tx.set(ref, {status: "active"}, {merge: true})});
  const actor = {uid: "owner", token: {email: OWNER_EMAIL}};
  const data = {uid: "target", role: "admin", expectedRevision: 0, settings: settings()};
  return {db, claims, data, call: (value = data, auth = actor) => handler({actor: auth, data: value}),
    failCommit: n => { failTransaction = n; }, failClaims: value => { failClaims = value; },
    hold: promise => { holdClaims = promise; }, email: value => { accountEmail = value; }};
}
test("single profile transaction persists role, quotas and permissions together", async () => {
  const f = fixture(), result = await f.call(), row = f.db.data.get("users/target");
  assert.equal(result.settingsApplied, true); assert.equal(result.claimsSynced, true);
  assert.equal(row.role, "admin"); assert.equal(row.aiTextRequestsPerDay, 40);
  assert.equal(row.canManageMusicCatalog, true); assert.equal(row.unrelated, "keep");
  assert.equal(row.managedSettingsRevision, 1); assert.equal(row.managedRoleSyncStatus, "synced");
  assert.equal(f.claims[0].values.unrelated, true);
});
test("rejected initial commit has no partial role, quota or claims write", async () => {
  const f = fixture(); f.failCommit(1);
  await assert.rejects(f.call());
  assert.deepEqual(f.db.data.get("users/target"), {role: "user", quotaPlan: "free", aiTextRequestsPerDay: 3, unrelated: "keep"});
  assert.equal(f.claims.length, 0);
});
test("unknown claims outcome remains fenced and cannot be blindly retried", async () => {
  const f = fixture(); f.failClaims(true);
  await assert.rejects(f.call(), e => e.details.profileCommitted === true && e.details.claimsPending === true);
  assert.equal(f.db.data.get("users/target").managedRoleSyncStatus, "pending");
  await assert.rejects(f.call({...f.data, role: "user", settings: {...settings(), quotaPlan: "free"}}));
  f.failClaims(false);
  await assert.rejects(f.call({...f.data, expectedRevision: 1}), e => e.details.projectionBlocked === true);
  assert.equal(f.db.data.get("users/target").managedSettingsRevision, 1);
  assert.equal(f.db.data.get("users/target").managedRoleSyncStatus, "pending");
  assert.equal(f.claims.length, 1);
  assert.equal(f.db.data.get("managedRoleProjections/target").state, "uncertain");
});
test("lost completion commit can be retried, completed replay performs no claims IO", async () => {
  const f = fixture(); f.failCommit(2);
  await assert.rejects(f.call(), e => e.details.profileCommitted === true);
  assert.equal(f.db.data.get("managedRoleProjections/target").state, "confirmed");
  await f.call(); const count = f.claims.length;
  assert.equal(count, 1);
  await f.call(); assert.equal(f.claims.length, count);
  assert.equal(f.db.data.get("users/target").managedSettingsRevision, 1);
});
test("parallel identical running requests dispatch only one claims update", {timeout: 5000}, async () => {
  const f = fixture(); let release;
  f.hold(new Promise(resolve => { release = resolve; }));
  const first = f.call();
  while (!f.claims.length) await new Promise(resolve => setImmediate(resolve));
  await assert.rejects(f.call(), e => e.details.projectionBlocked === true);
  assert.equal(f.claims.length, 1);
  release(); await first;
  await f.call({...f.data, expectedRevision: 1, settings: {...settings(), aiTextRequestsPerDay: 50}});
  assert.equal(f.claims.length, 2);
  assert.equal(f.db.data.get("managedRoleProjections/target").state, "complete");
});
test("a stale acknowledgment cannot close a different fence", async () => {
  const f = fixture(); let release;
  f.hold(new Promise(resolve => { release = resolve; }));
  const first = f.call();
  while (!f.claims.length) await new Promise(resolve => setImmediate(resolve));
  f.db.data.set("managedRoleProjections/target", {operation: "other", mode: "managed", attempt: "other", state: "running"});
  release(); await assert.rejects(first);
  assert.equal(f.db.data.get("managedRoleProjections/target").attempt, "other");
  assert.equal(f.db.data.get("managedRoleProjections/target").state, "running");
});
test("stale intent cannot overwrite a newer confirmed revision", async () => {
  const f = fixture(); await f.call();
  await f.call({...f.data, expectedRevision: 1, settings: {...settings(), aiTextRequestsPerDay: 50}});
  await assert.rejects(f.call(), e => e.code === "aborted");
  assert.equal(f.db.data.get("users/target").aiTextRequestsPerDay, 50);
});
test("different intent is blocked while claims projection is pending", async () => {
  const f = fixture(); let release; f.hold(new Promise(resolve => { release = resolve; }));
  const first = f.call();
  while (!f.claims.length) await new Promise(resolve => setImmediate(resolve));
  await assert.rejects(f.call({...f.data, settings: {...settings(), aiTextRequestsPerDay: 60}}), e => e.code === "failed-precondition");
  release(); await first;
  assert.equal(f.db.data.get("users/target").aiTextRequestsPerDay, 40);
});
test("invalid settings, nonowner, missing profile and deletion barrier reject before claims", async () => {
  const f = fixture();
  await assert.rejects(f.call({...f.data, settings: {...settings(), aiTextRequestsPerDay: 1.5}}));
  await assert.rejects(f.call(f.data, {uid: "other", token: {email: "other@example.invalid", role: "owner"}}));
  f.db.data.set("lifecycle/owner", {status: "deleting"}); await assert.rejects(f.call());
  f.db.data.delete("lifecycle/owner"); f.db.data.delete("users/target"); await assert.rejects(f.call());
  assert.equal(f.claims.length, 0);
});
test("paid quota requires verified entitlement; role cannot invent paid subscription", async () => {
  const f = fixture();
  await assert.rejects(f.call({...f.data, settings: {...settings(), quotaPlan: "studio"}}));
  assert.equal(f.claims.length, 0); assert.equal(f.db.data.get("users/target").role, "user");
});
test("fixed owner cannot be demoted and other accounts cannot become owner", async () => {
  const f = fixture();
  await assert.rejects(f.call({...f.data, role: "owner"}), e => e.code === "permission-denied");
  f.email(OWNER_EMAIL);
  const result = await f.call({...f.data, role: "user", settings: {...settings(), quotaPlan: "free", canManageMusicCatalog: false}});
  assert.equal(result.role, "owner");
  assert.equal(f.db.data.get("users/target").quotaPlan, "owner_unlimited");
  assert.equal(f.db.data.get("users/target").canManageMusicCatalog, true);
});
test("unknown subscription/payment fields cannot be smuggled into settings", async () => {
  const f = fixture();
  await assert.rejects(f.call({...f.data, settings: {...settings(), aiSubscriptionStatus: "active"}}), e => e.code === "invalid-argument");
  assert.equal(f.claims.length, 0); assert.equal(f.db.data.get("users/target").role, "user");
});
test("canonical canceled entitlement overrides stale active legacy profile", async () => {
  const f = fixture(); Object.assign(f.db.data.get("users/target"), {aiSubscriptionStatus: "active", aiSubscriptionPlan: "studio"});
  f.db.data.set("users/target/entitlements/ai", {status: "canceled", plan: "studio", periodEndEpochSeconds: Date.now() / 1000 + 1000});
  await assert.rejects(f.call({...f.data, settings: {...settings(), quotaPlan: "studio"}}));
  assert.equal(f.claims.length, 0); assert.equal(f.db.data.get("users/target").role, "user");
});
test("subscription ending during claims sync cannot leave a paid grant or stuck pending role", async () => {
  const f = fixture();
  f.db.data.set("users/target/entitlements/ai", {status: "active", plan: "studio", periodEndEpochSeconds: Date.now() / 1000 + 1000});
  let release; f.hold(new Promise(resolve => { release = resolve; }));
  const request = {...f.data, settings: {...settings(), quotaPlan: "studio"}};
  const result = f.call(request);
  while (!f.claims.length) await new Promise(resolve => setImmediate(resolve));
  f.db.data.set("users/target/entitlements/ai", {status: "canceled", plan: "studio"});
  release(); await assert.rejects(result, e => e.details.entitlementChanged === true && e.details.claimsSynced === true);
  const profile = f.db.data.get("users/target");
  assert.equal(profile.role, "admin"); assert.equal(profile.quotaPlan, "free");
  assert.equal(profile.aiTextRequestsPerDay, 30); assert.equal(profile.managedRoleSyncStatus, "synced");
  await assert.rejects(f.call(request));
});
test("actor lifecycle is checked again before completion commit", async () => {
  const f = fixture(); let release; f.hold(new Promise(resolve => { release = resolve; }));
  const result = f.call();
  while (!f.claims.length) await new Promise(resolve => setImmediate(resolve));
  f.db.data.set("lifecycle/owner", {status: "deleting"});
  release(); await assert.rejects(result, e => e.details.claimsPending === true);
  assert.equal(f.db.data.get("users/target").managedRoleSyncStatus, "pending");
});
test("a normal user can retain a verified paid quota without gaining staff or changing entitlement", async () => {
  const f = fixture();
  const entitlement = {status: "active", plan: "creator", periodEndEpochSeconds: Date.now() / 1000 + 3600};
  f.db.data.set("users/target/entitlements/ai", entitlement);
  await f.call({...f.data, role: "user", settings: {...settings(), quotaPlan: "creator"}});
  const profile = f.db.data.get("users/target");
  assert.equal(profile.role, "user"); assert.equal(profile.quotaPlan, "creator");
  assert.equal(profile.canManageMusicCatalog, false); assert.equal(profile.canModerateProfiles, false);
  assert.equal(f.claims[0].values.isStaff, false);
  assert.deepEqual(f.db.data.get("users/target/entitlements/ai"), entitlement);
});
test("managed daily-limit bounds reject invalid values before dispatching any claims", async () => {
  const f = fixture();
  for (const limit of [0, -1, 100001, 1.5, Infinity, "240"]) {
    await assert.rejects(f.call({...f.data, settings: {...settings(), aiTextRequestsPerDay: limit}}), error => error.code === "invalid-argument");
  }
  assert.equal(f.claims.length, 0);
  assert.equal(f.db.data.get("users/target").role, "user");
});
