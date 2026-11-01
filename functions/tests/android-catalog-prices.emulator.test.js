"use strict";
// Rules/Firestore transaction contract, not an Android SDK/device UI test.
const test = require("node:test"), assert = require("node:assert/strict"), {isDeepStrictEqual} = require("node:util");
const fs = require("node:fs"), path = require("node:path");
const {initializeTestEnvironment, assertFails, assertSucceeds} = require("@firebase/rules-unit-testing");
const {doc, getDoc, setDoc, updateDoc, runTransaction, writeBatch} = require("firebase/firestore");
let environment;
const publicData = () => ({name: "Piece", currency: "EUR", price: 39.9, availableForSale: true, stockQuantity: 8,
  categoryId: "main", isVisibleInApp: true, variants: [{id: "v1", price: 39.9, availableForSale: true, sku: "MAIN-M"}]});
const privateData = () => ({costCurrency: "EUR", unitCost: 12, variantCosts: {v1: 11}, pricingPlan: {keep: true}, future: "keep"});
function owner() { return environment.authenticatedContext("test-owner", {role: "owner"}).firestore(); }
async function snapshot(db) { return {
  product: (await getDoc(doc(db, "merchandise/piece"))).data(), costs: (await getDoc(doc(db, "merchandiseCosts/piece"))).data(),
}; }
async function save(db, expected, price = 44.9) {
  return runTransaction(db, async tx => {
    const pub = doc(db, "merchandise/piece"), priv = doc(db, "merchandiseCosts/piece");
    const product = (await tx.get(pub)).data(), costs = (await tx.get(priv)).data();
    const category = (await tx.get(doc(db, "merchCategories/main"))).data();
    if (!isDeepStrictEqual(product, expected.product) || !isDeepStrictEqual(costs, expected.costs)) throw Error("stale editor");
    if (product.isVisibleInApp && category?.isVisibleInApp !== true) throw Error("category unavailable");
    tx.update(pub, {price});
    // Complete read-before-write private document; merge would retain nested cleared costs.
    tx.set(priv, {...costs, unitCost: 13, variantCosts: {}});
  });
}
test.before(async () => {
  assert.match(process.env.FIRESTORE_EMULATOR_HOST || "", /^(127\.0\.0\.1|localhost):8187$/);
  environment = await initializeTestEnvironment({projectId: "demo-skydown-catalog", firestore: {
    rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8"), host: "127.0.0.1", port: 8187,
  }});
});
test.beforeEach(async () => {
  await environment.clearFirestore();
  await environment.withSecurityRulesDisabled(async context => {
    const db = context.firestore();
    await setDoc(doc(db, "merchandise/piece"), publicData());
    await setDoc(doc(db, "merchandiseCosts/piece"), privateData());
    await setDoc(doc(db, "merchCategories/main"), {name: "Main", isVisibleInApp: true});
  });
});
test.after(async () => { if (environment) await environment.cleanup(); });
test("owner saves public prices and private costs atomically; nested clear and unknown fields survive", async () => {
  const db = owner(); await save(db, await snapshot(db));
  const result = await snapshot(db);
  assert.equal(result.product.price, 44.9); assert.equal(result.product.stockQuantity, 8); assert.equal(result.product.availableForSale, true);
  assert.equal(result.product.unitCost, undefined); assert.equal(result.costs.unitCost, 13);
  assert.deepEqual(result.costs.variantCosts, {}); assert.deepEqual(result.costs.pricingPlan, {keep: true}); assert.equal(result.costs.future, "keep");
});
test("public catalog is readable, private costs are not readable by customer or anonymous session", async () => {
  for (const db of [environment.unauthenticatedContext().firestore(), environment.authenticatedContext("customer", {role: "user"}).firestore()]) {
    await assertSucceeds(getDoc(doc(db, "merchandise/piece")));
    await assertFails(getDoc(doc(db, "merchandiseCosts/piece")));
  }
});
test("admin/customer cannot change category or price; failed batch changes neither document", async () => {
  for (const role of ["admin", "user"]) {
    const db = environment.authenticatedContext(`test-${role}`, {role}).firestore();
    await assertFails(updateDoc(doc(db, "merchCategories/main"), {name: "forged"}));
    const batch = writeBatch(db); batch.update(doc(db, "merchandise/piece"), {price: 0}); batch.set(doc(db, "merchandiseCosts/piece"), {unitCost: 0});
    await assertFails(batch.commit());
  }
  const result = await snapshot(owner()); assert.equal(result.product.price, 39.9); assert.equal(result.costs.unitCost, 12);
});
test("changed private costs reject old editor without changing the customer price", async () => {
  const db = owner(), expected = await snapshot(db);
  await updateDoc(doc(db, "merchandiseCosts/piece"), {unitCost: 99});
  await assert.rejects(save(db, expected), /stale editor/);
  assert.equal((await snapshot(db)).product.price, 39.9);
});
test("changed stock rejects old editor", async () => {
  const db = owner(), expected = await snapshot(db);
  await updateDoc(doc(db, "merchandise/piece"), {stockQuantity: 7});
  await assert.rejects(save(db, expected), /stale editor/);
});
test("hidden category prevents published-product edit", async () => {
  const db = owner(), expected = await snapshot(db);
  await updateDoc(doc(db, "merchCategories/main"), {isVisibleInApp: false});
  await assert.rejects(save(db, expected), /category unavailable/);
});
test("competing editors cannot silently overwrite one another", async () => {
  const db = owner(), expected = await snapshot(db);
  const results = await Promise.allSettled([save(db, expected, 42), save(db, expected, 43)]);
  assert.equal(results.filter(result => result.status === "fulfilled").length, 1);
});
test("owner can create and edit category metadata", async () => {
  const db = owner();
  await assertSucceeds(setDoc(doc(db, "merchCategories/horizon"), {name: "Horizon", slug: "horizon", sortOrder: 20, isVisibleInApp: false}));
  await assertSucceeds(updateDoc(doc(db, "merchCategories/horizon"), {name: "Horizon 22", slug: "horizon-22"}));
});
