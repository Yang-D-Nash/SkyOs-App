"use strict";
// Actual local Rules, not production writes or native SDK/UI acceptance.
const test = require("node:test"), assert = require("node:assert/strict");
const fs = require("node:fs"), path = require("node:path");
const {initializeTestEnvironment, assertFails, assertSucceeds} = require("@firebase/rules-unit-testing");
const {doc, getDoc, setDoc, updateDoc, deleteDoc, writeBatch, runTransaction} = require("firebase/firestore");
let env;
const owner = () => env.authenticatedContext("owner-test", {role: "owner"}).firestore();
test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(127\.0\.0\.1|localhost):8187$/);
  env = await initializeTestEnvironment({projectId: "demo-skydown-catalog", firestore: {
    rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8"), host: "127.0.0.1", port: 8187,
  }});
});
test.beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async context => {
    const db = context.firestore();
    await setDoc(doc(db, "merchCategories/main"), {name: "Main", isVisibleInApp: true});
    await setDoc(doc(db, "merchCategories/hidden"), {name: "Hidden", isVisibleInApp: false});
    await setDoc(doc(db, "merchandise/piece"), {name: "Piece", categoryId: "main", isVisibleInApp: true});
    await setDoc(doc(db, "appConfig/paymentMethods"), {stripe: {keep: true}, aiSubscriptions: {enabled: false, yearly: "keep", future: {keep: true}}});
  });
});
test.after(async () => { if (env) await env.cleanup(); });
test("owner cannot hard-delete a category even after observing zero references", async () => {
  const db = owner(); await assertFails(deleteDoc(doc(db, "merchCategories/hidden")));
  await assertFails(deleteDoc(doc(db, "merchCategories/main")));
  assert.equal((await getDoc(doc(db, "merchandise/piece"))).data().categoryId, "main");
});
test("soft hiding and restoring a category retain every product assignment", async () => {
  const db = owner(); const ref = doc(db, "merchCategories/main");
  await assertSucceeds(updateDoc(ref, {isVisibleInApp: false}));
  assert.equal((await getDoc(doc(db, "merchandise/piece"))).data().categoryId, "main");
  await assertSucceeds(updateDoc(ref, {isVisibleInApp: true}));
});
test("draft and visible products cannot reference a missing category", async () => {
  const db = owner();
  for (const isVisibleInApp of [false, true]) await assertFails(setDoc(doc(db, `merchandise/missing-${isVisibleInApp}`), {categoryId: "gone", isVisibleInApp}));
  await assertSucceeds(setDoc(doc(db, "merchandise/unassigned"), {categoryId: "", isVisibleInApp: false}));
});
test("hidden categories accept drafts, not newly published or reassigned visible products", async () => {
  const db = owner();
  await assertSucceeds(setDoc(doc(db, "merchandise/draft"), {categoryId: "hidden", isVisibleInApp: false}));
  await assertFails(updateDoc(doc(db, "merchandise/draft"), {isVisibleInApp: true}));
  await assertFails(updateDoc(doc(db, "merchandise/piece"), {categoryId: "hidden"}));
});
test("after-state validation supports atomic new category plus draft and rejects delete plus assignment", async () => {
  const db = owner(); const create = writeBatch(db);
  create.set(doc(db, "merchCategories/new"), {name: "New", isVisibleInApp: true});
  create.set(doc(db, "merchandise/new"), {categoryId: "new", isVisibleInApp: true});
  await assertSucceeds(create.commit());
  const unsafe = writeBatch(db); unsafe.delete(doc(db, "merchCategories/new")); unsafe.update(doc(db, "merchandise/piece"), {categoryId: "new"});
  await assertFails(unsafe.commit());
});
test("admin/customer cannot change configuration, categories or product references", async () => {
  for (const role of ["admin", "user"]) {
    const db = env.authenticatedContext(`test-${role}`, {role}).firestore();
    await assertFails(updateDoc(doc(db, "appConfig/paymentMethods"), {"aiSubscriptions.enabled": true}));
    await assertFails(updateDoc(doc(db, "merchCategories/main"), {isVisibleInApp: false}));
    await assertFails(updateDoc(doc(db, "merchandise/piece"), {categoryId: "hidden"}));
  }
});
test("subscription CAS transaction preserves unrelated configuration and rejects a stale snapshot", async () => {
  const db = owner(), ref = doc(db, "appConfig/paymentMethods");
  const expected = (await getDoc(ref)).data().aiSubscriptions;
  async function save() { await runTransaction(db, async tx => {
    const current = (await tx.get(ref)).data().aiSubscriptions;
    assert.deepStrictEqual(current, expected, "stale editor");
    tx.update(ref, {aiSubscriptions: {...current, iosCreatorProductId: "creator"}});
  }); }
  await save(); const value = (await getDoc(ref)).data();
  assert.deepEqual(value.stripe, {keep: true}); assert.equal(value.aiSubscriptions.yearly, "keep"); assert.deepEqual(value.aiSubscriptions.future, {keep: true});
  await assert.rejects(save(), /stale editor/);
});
test("competing subscription editors admit only one original-snapshot write", async () => {
  const db = owner(), ref = doc(db, "appConfig/paymentMethods");
  const expected = (await getDoc(ref)).data().aiSubscriptions;
  const save = value => runTransaction(db, async tx => {
    const current = (await tx.get(ref)).data().aiSubscriptions;
    assert.deepStrictEqual(current, expected, "stale editor");
    tx.update(ref, {aiSubscriptions: {...current, iosCreatorProductId: value}});
  });
  const results = await Promise.allSettled([save("first"), save("second")]);
  assert.equal(results.filter(value => value.status === "fulfilled").length, 1);
});
test("concurrent category hiding and assignment never removes the referenced category", async () => {
  const db = owner();
  await Promise.allSettled([updateDoc(doc(db, "merchCategories/main"), {isVisibleInApp: false}),
    setDoc(doc(db, "merchandise/concurrent"), {categoryId: "main", isVisibleInApp: true})]);
  assert.equal((await getDoc(doc(db, "merchCategories/main"))).exists(), true);
  assert.equal((await getDoc(doc(db, "merchandise/piece"))).data().categoryId, "main");
});
