"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const {initializeTestEnvironment, assertFails} = require("@firebase/rules-unit-testing");
const {doc, setDoc, getDoc, deleteDoc, runTransaction} = require("firebase/firestore");
const {readOwnerAiBudget, ownerAiBudgetLedger} = require("../src/security/owner-ai-budget");
const {runAuthorizedAiText, streamAiText} = require("../src/security/ai-text-stream");
let environment;

test.before(async () => {
  assert.ok(process.env.FIRESTORE_EMULATOR_HOST, "This test requires a local emulator");
  environment = await initializeTestEnvironment({projectId: "demo-skydown-budget",
    firestore: {rules: fs.readFileSync(path.resolve(__dirname, "../../firestore.rules"), "utf8")}});
});
test.after(async () => { if (environment) await environment.cleanup(); });

test("parallel reservations cannot spend the final monthly allowance twice", async () => {
  await environment.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    const reference = doc(db, "users/owner/aiBudget/2026-10");
    await setDoc(reference, {monthKey: "2026-10", currency: "EUR", reservedEurMicros: 14_980_000});
    const reserve = () => runTransaction(db, async (transaction) => {
      const adapter = {get: async (ref) => {
        const snapshot = await transaction.get(ref);
        return {exists: snapshot.exists(), data: () => snapshot.data()};
      }};
      const decision = await readOwnerAiBudget(adapter, reference, "2026-10",
        {estimateCurrency: "EUR", estimatedCostMicros: 12_000, weight: 1});
      if (!decision.allowed) throw new Error(decision.reason);
      transaction.set(reference, ownerAiBudgetLedger("2026-10", decision));
    });
    const outcomes = await Promise.allSettled([reserve(), reserve()]);
    assert.equal(outcomes.filter((result) => result.status === "fulfilled").length, 1);
    assert.equal((await getDoc(reference)).data().reservedEurMicros, 14_992_000);
    const next = doc(db, "users/owner/aiBudget/2026-11");
    const fresh = await readOwnerAiBudget({get: async (ref) => {
      const snapshot = await getDoc(ref);
      return {exists: snapshot.exists(), data: () => snapshot.data()};
    }}, next, "2026-11", {estimateCurrency: "EUR", estimatedCostMicros: 12_000});
    assert.equal(fresh.nextEurMicros, 12_000);
  });
});

test("clients including owner cannot reset or delete the budget ledger", async () => {
  const db = environment.authenticatedContext("owner", {role: "owner"}).firestore();
  await assertFails(setDoc(doc(db, "users/owner/aiBudget/2026-10"), {reservedEurMicros: 0}));
  await assertFails(deleteDoc(doc(db, "users/owner/aiBudget/2026-10")));
});

test("budget rejection prevents stream generation and chunk delivery", async () => {
  await environment.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    const reference = doc(db, "users/stream-denied/aiBudget/2026-10");
    await setDoc(reference, {monthKey: "2026-10", currency: "EUR", reservedEurMicros: 15_000_000});
    let generations = 0;
    await assert.rejects(runAuthorizedAiText({
      authorize: () => runTransaction(db, async (transaction) => {
        const decision = await readOwnerAiBudget({get: async (ref) => {
          const snapshot = await transaction.get(ref);
          return {exists: snapshot.exists(), data: () => snapshot.data()};
        }}, reference, "2026-10", {estimateCurrency: "EUR", estimatedCostMicros: 12_000});
        if (!decision.allowed) throw new Error(decision.reason);
        transaction.set(reference, ownerAiBudgetLedger("2026-10", decision));
        return decision;
      }),
      generate: async () => { generations++; throw new Error("Must not reach provider"); },
    }), /owner_monthly_budget_reached/);
    assert.equal(generations, 0);
    assert.equal((await getDoc(reference)).data().reservedEurMicros, 15_000_000);
  });
});

test("reservation is committed before streaming and retained on delivery failure", async () => {
  await environment.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    const reference = doc(db, "users/stream-disconnected/aiBudget/2026-10");
    await setDoc(reference, {monthKey: "2026-10", currency: "EUR", reservedEurMicros: 0});
    let generations = 0; let deliveries = 0;
    await assert.rejects(runAuthorizedAiText({
      authorize: () => runTransaction(db, async (transaction) => {
        const decision = await readOwnerAiBudget({get: async (ref) => {
          const snapshot = await transaction.get(ref);
          return {exists: snapshot.exists(), data: () => snapshot.data()};
        }}, reference, "2026-10", {estimateCurrency: "EUR", estimatedCostMicros: 12_000});
        if (!decision.allowed) throw new Error(decision.reason);
        transaction.set(reference, ownerAiBudgetLedger("2026-10", decision));
        return decision;
      }),
      generate: async () => {
        assert.equal((await getDoc(reference)).data().reservedEurMicros, 12_000);
        return streamAiText({request: {}, generateStream: () => {
          generations++;
          return {stream: (async function* () { yield {text: "partial"}; yield {text: "late"}; })(),
            response: Promise.resolve({text: "partiallate"})};
        }, onChunk: async () => { deliveries++; throw new Error("client disconnected"); }});
      },
    }), /client disconnected/);
    assert.equal(generations, 1); assert.equal(deliveries, 1);
    assert.equal((await getDoc(reference)).data().reservedEurMicros, 12_000);
  });
});
