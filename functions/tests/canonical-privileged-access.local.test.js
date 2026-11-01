"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const {createCanonicalPrivilegedAccess} = require("../src/security/canonical-privileged-access");
const {OWNER_EMAIL} = require("../src/security/constants");
const auth = {uid: "staff", token: {role: "admin", email: "staff@example.invalid"}};
test("pending or unknown projection does not accept an old privileged claim", async () => {
  for (const status of ["pending", "unknown", undefined]) {
    const gate = createCanonicalPrivilegedAccess({readUser: async () => ({role: "admin", managedSettingsRevision: 1, managedRoleSyncStatus: status})});
    assert.equal(await gate.isAdmin(auth), false);
    await assert.rejects(gate.assertAdmin(auth), e => e.code === "permission-denied");
  }
});
test("canonical downgrade revokes access without waiting for token refresh", async () => {
  let profile = {role: "admin", managedSettingsRevision: 1, managedRoleSyncStatus: "synced"};
  const gate = createCanonicalPrivilegedAccess({readUser: async () => profile});
  assert.equal(await gate.isAdmin(auth), true);
  profile = {...profile, role: "user", isAdmin: true};
  assert.equal(await gate.isStaff(auth), false);
});
test("missing profile, deleting and migrated accounts do not fall back to token", async () => {
  for (const profile of [null, {role: "admin", accountStatus: "deleting"}, {role: "admin", accountStatus: "migrated"}]) {
    assert.equal(await createCanonicalPrivilegedAccess({readUser: async () => profile}).isAdmin(auth), false);
  }
});
test("legacy admin profile remains supported but token-only admin does not", async () => {
  assert.equal(await createCanonicalPrivilegedAccess({readUser: async () => ({isAdmin: true})}).isAdmin(auth), true);
  assert.equal(await createCanonicalPrivilegedAccess({readUser: async () => ({role: "user"})}).isAdmin(auth), false);
});
test("fixed verified owner keeps projection recovery without a new read", async () => {
  const gate = createCanonicalPrivilegedAccess({readUser: async () => { throw Error("unexpected IO"); }});
  await gate.assertOwner({uid: "owner", token: {email: OWNER_EMAIL, email_verified: true}});
});
test("unverified owner and other owner claims do not grant owner access", async () => {
  const gate = createCanonicalPrivilegedAccess({readUser: async () => ({role: "owner", isAdmin: true})});
  for (const token of [{role: "owner"}, {email: OWNER_EMAIL, email_verified: false}]) {
    await assert.rejects(gate.assertOwner({uid: "uid", token}), e => e.code === "permission-denied");
  }
});
test("canonical read failure propagates and is never replaced by claims", async () => {
  const failure = Error("local read unavailable");
  const gate = createCanonicalPrivilegedAccess({readUser: async () => { throw failure; }});
  await assert.rejects(gate.isAdmin(auth), e => e === failure);
});
test("unauthenticated requests cannot start the canonical read", async () => {
  const gate = createCanonicalPrivilegedAccess({readUser: async () => { throw Error("unexpected IO"); }});
  assert.equal(await gate.isAdmin(null), false);
});
