"use strict";
// Separate emulator-only codebase. Never imports deployable index.js or a model SDK.
const {onCall, HttpsError} = require("firebase-functions/v2/https");
const {initializeApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
const {readOwnerAiBudget, ownerAiBudgetLedger} = require("../../../src/security/owner-ai-budget");
const {runAuthorizedAiText, streamAiText, deliverAiTextChunk} = require("../../../src/security/ai-text-stream");

const projectId = process.env.GCLOUD_PROJECT;
if (process.env.FUNCTIONS_EMULATOR !== "true" || projectId !== "demo-skydown-stream" ||
    !process.env.FIRESTORE_EMULATOR_HOST) {
  throw new Error("AI stream fixture requires the isolated local emulator project");
}
initializeApp({projectId});
const db = getFirestore();

exports.localAiStream = onCall({region: "us-central1"}, async (request, response) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Local sign-in required");
  const ledger = db.doc(`users/${request.auth.uid}/aiBudget/2026-10`);
  const metrics = db.doc(`testMetrics/${request.auth.uid}`);
  const {result} = await runAuthorizedAiText({
    authorize: () => db.runTransaction(async (transaction) => {
      const decision = await readOwnerAiBudget(transaction, ledger, "2026-10",
        {estimateCurrency: "EUR", estimatedCostMicros: 12_000});
      if (!decision.allowed) throw new HttpsError("resource-exhausted", decision.reason);
      transaction.set(ledger, ownerAiBudgetLedger("2026-10", decision));
      return decision;
    }),
    generate: async () => {
      const {FieldValue} = require("firebase-admin/firestore");
      await metrics.set({generations: FieldValue.increment(1)}, {merge: true});
      if (!request.acceptsStreaming) return "Hello world";
      return streamAiText({request: {}, generateStream: () => ({
        stream: (async function* () {
          yield {text: "Hello "};
          if (request.data?.abortTest) await new Promise((resolve) => setTimeout(resolve, 300));
          yield {text: "world"};
        })(), response: Promise.resolve({text: "Hello world"}),
      }), onChunk: async (chunk) => {
        await deliverAiTextChunk(response, chunk);
        await metrics.set({deliveries: FieldValue.increment(1)}, {merge: true});
      }});
    },
  });
  return {reply: result, historyRetentionDays: 30, usage: {remainingForKind: 4, limitForKind: 5}};
});
