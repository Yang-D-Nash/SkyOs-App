"use strict";
const {createHash} = require("node:crypto");

const MODEL = "gemini-3.5-flash-lite";
const LOCATION = "eu";
const MAX_PROMPT_BYTES = 32000;
const MAX_OUTPUT_TOKENS = 1024;
const RESERVATION_EUR_MICROS = 30000;
const MONTHLY_EUR_MICROS = 2000000;
const REVISION = "vertex-text-eu-20261026-v1";
const legacy = new Set(["gemini-2.5-flash-lite", MODEL]);
const integer = value => Number.isSafeInteger(value) && value >= 0;

function textRouteError(reason) {
  return Object.assign(new Error(reason), {reason});
}

function resolveTextRouteModel(value) {
  if (!legacy.has(value)) throw textRouteError("text_route_not_priced");
  return MODEL;
}

function boundedTextRequest({modelName, prompt, maxOutputTokens}) {
  resolveTextRouteModel(modelName);
  if (typeof prompt !== "string" || !prompt.trim() || Buffer.byteLength(prompt, "utf8") > MAX_PROMPT_BYTES) {
    throw textRouteError("text_context_limit");
  }
  if (!Number.isSafeInteger(maxOutputTokens) || maxOutputTokens < 1) throw textRouteError("text_output_invalid");
  return {modelName: MODEL, prompt, config: {location: LOCATION,
    maxOutputTokens: Math.min(MAX_OUTPUT_TOKENS, maxOutputTokens),
    thinkingConfig: {thinkingLevel: "MINIMAL", includeThoughts: false}}};
}

/** Shared by ALL accounts, including staff/owner. Estimates, not a Firebase invoice cap.
 * Standard EU tariff: $0.33/M input + $2.75/M total output (26 Oct 2026).
 * <=32k UTF-8 bytes + 256 overhead tokens + 1024 output gives ~$0.01346.
 * 0.03 EUR is a conservative reservation using an explicit 2 EUR/USD allowance,
 * not a claimed spot exchange rate. No tools, images, candidates or automatic fallback.
 */
async function prepareTextRouteReservation({transaction: tx, firestore, uid, requestId, now = Date.now(),
  readAccountWriteLifecycle, recordAccountWriteLifecycle}) {
  if (typeof uid !== "string" || !uid || typeof requestId !== "string" ||
      !/^[a-zA-Z0-9_.:-]{1,120}$/.test(requestId) || !integer(now)) throw textRouteError("text_request_invalid");
  const month = new Date(now).toISOString().slice(0,7);
  const ledgerRef = firestore.collection("aiTextRouteBudgets").doc(month);
  const key = createHash("sha256").update(`${uid}:${requestId}`).digest("hex");
  const requestRef = ledgerRef.collection("requests").doc(key);
    const [barrier, snapshot, prior] = await Promise.all([
      readAccountWriteLifecycle(tx, firestore, uid), tx.get(ledgerRef), tx.get(requestRef),
    ]);
    if (prior.exists) throw textRouteError("text_request_already_reserved");
    const data = snapshot.data();
    if (snapshot.exists && (data.currency !== "EUR" || data.month !== month ||
      data.revision !== REVISION || !integer(data.reservedEurMicros))) throw textRouteError("text_budget_invalid");
    const next = (data?.reservedEurMicros ?? 0) + RESERVATION_EUR_MICROS;
    if (!Number.isSafeInteger(next) || next > MONTHLY_EUR_MICROS) throw textRouteError("text_monthly_budget_reached");
    return {allowed: true, remainingEurMicros:MONTHLY_EUR_MICROS-next, commit() {
      recordAccountWriteLifecycle(tx, barrier);
      tx.set(ledgerRef, {currency:"EUR",month,revision:REVISION,reservedEurMicros:next,
        limitEurMicros:MONTHLY_EUR_MICROS,model:MODEL,location:LOCATION});
      tx.set(requestRef, {currency:"EUR",revision:REVISION,reservedEurMicros:RESERVATION_EUR_MICROS,
        createdAtMillis:now,state:"reserved"});
    }};
}

// Compatibility entry for local callers; production admission composes the prepared write in its own transaction.
async function reserveTextRoute(args) {
  return args.firestore.runTransaction(async transaction => {
    const prepared = await prepareTextRouteReservation({...args, transaction}); prepared.commit();
    return {remainingEurMicros: prepared.remainingEurMicros};
  });
}

function presentTextRouteError(error, HttpsError) {
  if (!error?.reason) return error;
  if (error.reason === "text_monthly_budget_reached") return new HttpsError("resource-exhausted",
    "Das gemeinsame KI-Textbudget dieses Monats ist ausgeschöpft. Gespeicherte Chats bleiben erhalten.");
  if (error.reason === "text_request_already_reserved") return new HttpsError("already-exists",
    "Diese KI-Anfrage wurde bereits angenommen. Es wird kein zweiter Modellaufruf gestartet.");
  if (error.reason === "text_context_limit") return new HttpsError("invalid-argument",
    "Der Kontext ist zu lang. Bitte kürze deine Anfrage oder starte ein neues Gespräch.");
  return new HttpsError("failed-precondition", "Der KI-Textpfad muss sicher abgeglichen werden. Bitte später erneut versuchen.");
}

module.exports = {MODEL,LOCATION,MAX_PROMPT_BYTES,MAX_OUTPUT_TOKENS,RESERVATION_EUR_MICROS,
  MONTHLY_EUR_MICROS,REVISION,resolveTextRouteModel,boundedTextRequest,reserveTextRoute,prepareTextRouteReservation,presentTextRouteError};
