"use strict";
// Existing Rules payload/access contract only, not execution of native transaction adapters.
const test = require("node:test"), assert = require("node:assert/strict");
const fs = require("node:fs"), path = require("node:path");
const {initializeTestEnvironment, assertFails, assertSucceeds} = require("@firebase/rules-unit-testing");
const {doc, setDoc, updateDoc, getDoc, Timestamp, serverTimestamp} = require("firebase/firestore");
const projectId = "demo-skydown-title";
const createdAt = Timestamp.fromMillis(1700000000000);
let environment;
const record = source => ({source, title: "Original", createdAt, updatedAt: createdAt});
const reference = (db, source = "bot") => doc(db, "users/alice/aiSessions/" + source);
const alice = () => environment.authenticatedContext("alice", {role: "user"}).firestore();
async function seed(target, data) {
  await environment.withSecurityRulesDisabled(ctx => setDoc(doc(ctx.firestore(), target), data));
}
test.before(async () => {
  assert.equal(process.env.FIRESTORE_EMULATOR_HOST, "127.0.0.1:8189", "Local emulator only; no production fallback");
  assert.ok(projectId.startsWith("demo-"));
  environment = await initializeTestEnvironment({projectId, firestore: {host: "127.0.0.1", port: 8189,
    rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
});
test.beforeEach(async () => {
  await environment.clearFirestore();
  await seed("system/runtimeConfig", {lockdown: false, userWritesEnabled: true});
  await seed("users/alice", {role: "user", isAdmin: false});
  for (const source of ["bot", "agent"]) await seed("users/alice/aiSessions/" + source, record(source));
});
test.after(async () => { if (environment) await environment.cleanup(); });

test("own bot/agent title patch is allowed and preserves identity metadata", async () => {
  const db = alice();
  for (const source of ["bot", "agent"]) {
    await assertSucceeds(updateDoc(reference(db, source), {title: "Cloud title", updatedAt: serverTimestamp()}));
    const row = (await getDoc(reference(db, source))).data();
    assert.equal(row.title, "Cloud title"); assert.equal(row.source, source);
    assert.ok(row.createdAt.isEqual(createdAt)); assert.ok(row.updatedAt.toMillis() > createdAt.toMillis());
  }
});
test("another account cannot read or rename a private AI chat", async () => {
  const db = environment.authenticatedContext("bob", {role: "user"}).firestore();
  await assertFails(getDoc(reference(db)));
  await assertFails(updateDoc(reference(db), {title: "Foreign write", updatedAt: serverTimestamp()}));
});
test("anonymous access cannot read or rename AI chat titles", async () => {
  const db = environment.unauthenticatedContext().firestore();
  await assertFails(getDoc(reference(db)));
  await assertFails(updateDoc(reference(db), {title: "Anonymous write", updatedAt: serverTimestamp()}));
});
test("empty and overlong title payloads are rejected", async () => {
  const db = alice();
  for (const title of ["", "x".repeat(121)]) await assertFails(updateDoc(reference(db), {title, updatedAt: serverTimestamp()}));
  assert.equal((await getDoc(reference(db))).data().title, "Original");
});
test("120 ASCII characters fit the existing server boundary", async () => {
  const db = alice(), title = "x".repeat(120);
  await assertSucceeds(updateDoc(reference(db), {title, updatedAt: serverTimestamp()}));
  assert.equal((await getDoc(reference(db))).data().title, title);
});
test("no extra operation or private data field can enter the title document", async () => {
  await assertFails(updateDoc(reference(alice()), {title: "New", updatedAt: serverTimestamp(), operationId: "not-in-schema"}));
});
test("invalid timestamp type is rejected", async () => {
  await assertFails(updateDoc(reference(alice()), {title: "New", updatedAt: "not-a-timestamp"}));
});
test("lockdown and disabled user writes deny renaming", async () => {
  const db = alice();
  for (const config of [{lockdown: true, userWritesEnabled: true}, {lockdown: false, userWritesEnabled: false}]) {
    await seed("system/runtimeConfig", config);
    await assertFails(updateDoc(reference(db), {title: "New", updatedAt: serverTimestamp()}));
  }
});
test("account deletion fence denies renaming", async () => {
  await seed("accountCommerceLifecycle/alice", {status: "deleting"});
  await assertFails(updateDoc(reference(alice()), {title: "New", updatedAt: serverTimestamp()}));
});
test("update-only call cannot recreate a missing session", async () => {
  const ref = doc(alice(), "users/alice/aiSessions/missing");
  await assertFails(updateDoc(ref, {title: "New", updatedAt: serverTimestamp()}));
  assert.equal((await getDoc(ref)).exists(), false);
});
