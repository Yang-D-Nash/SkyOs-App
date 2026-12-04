"use strict";

// Ablauf einer Co-Writer-Anfrage (nach Zugangs-/Kontingentprüfung durch den Aufrufer):
// Eingabe prüfen → Stil-Profil laden → Material aufbereiten → FreeLLMAPI → JSON lesen → bei STIL_ANALYSE
// Profil speichern. Alle IO-Wege kommen als Abhängigkeiten herein, damit dieses Modul ohne SDK testbar bleibt.
const {MODES, composeCoWriterMessages, MAX_INPUT_CHARS} = require("./cowriter-prompt");
const {parseCoWriterResult} = require("./cowriter-result");
const {prepareCoWriterMaterial, MAX_IMAGES, MAX_AUDIO, MAX_NOTES_CHARS} = require("./cowriter-material");
const {CREDIT_COSTS} = require("../ai/credits");

const ACTIONS = Object.freeze(["generate", "profile", "clear_profile"]);
const MAX_MEDIA_CHARS = 8_500_000; // Base64 gesamt, bleibt unter dem 10-MB-Limit eines Callables.
const OUTPUT_TOKENS = 2048;
const TEMPERATURE = 0.85;
const MAX_ATTEMPTS = 2;

class CoWriterInputError extends Error {}

function boundedInt(value, min, max) {
  const number = Number(value);
  return Number.isInteger(number) && number >= min && number <= max ? number : null;
}

function mediaList(value, limit, typeCheck) {
  if (value == null) return [];
  if (!Array.isArray(value) || value.length > limit) throw new CoWriterInputError("Zu viele Anhänge.");
  return value.map(item => {
    const data = typeof item?.data === "string" ? item.data.replace(/\s/g, "") : "";
    const mimeType = typeof item?.mimeType === "string" ? item.mimeType.toLowerCase() : "";
    if (!data || !/^[A-Za-z0-9+/=]+$/.test(data) || !typeCheck(mimeType)) {
      throw new CoWriterInputError("Ein Anhang hat ein nicht unterstütztes Format.");
    }
    return {data, mimeType, source: item?.source === "video" ? "video" : "file"};
  });
}

function normalizeCoWriterRequest(data, {imageTypes, audioTypes}) {
  const action = ACTIONS.includes(data?.action) ? data.action : "generate";
  if (action !== "generate") return {action};
  const mode = typeof data?.mode === "string" ? data.mode.toUpperCase() : "";
  if (!MODES.includes(mode)) throw new CoWriterInputError("Unbekannter Co-Writer-Modus.");
  const input = typeof data?.input === "string" ? data.input.trim() : "";
  if (input.length > MAX_INPUT_CHARS) throw new CoWriterInputError("Die Eingabe ist zu lang.");
  const material = data?.material && typeof data.material === "object" ? data.material : {};
  const notes = typeof material.notes === "string" ? material.notes.trim().slice(0, MAX_NOTES_CHARS) : "";
  const images = mediaList(material.images, MAX_IMAGES, type => imageTypes.has(type));
  const audio = mediaList(material.audio, MAX_AUDIO, type => audioTypes.has(type));
  const mediaChars = [...images, ...audio].reduce((sum, item) => sum + item.data.length, 0);
  if (mediaChars > MAX_MEDIA_CHARS) throw new CoWriterInputError("Die Anhänge sind zusammen zu groß.");
  const hasMaterial = Boolean(notes || images.length || audio.length);
  if (mode === "BILD" && !images.length) throw new CoWriterInputError("Für BILD brauchst du ein Foto oder Video.");
  if (mode === "MATERIAL_AUSWERTEN" && !hasMaterial) throw new CoWriterInputError("Füge zuerst Material hinzu.");
  if (!input && !hasMaterial) throw new CoWriterInputError("Schreib, worum es gehen soll.");
  if (mode === "STIL_ANALYSE" && input.length < 80 && !notes) {
    throw new CoWriterInputError("Für die Stil-Analyse brauche ich ein paar eigene Zeilen (mindestens 80 Zeichen).");
  }
  return {
    action, mode, input, material: {notes, images, audio},
    bpm: boundedInt(data?.bpm, 50, 220), bars: boundedInt(data?.bars, 2, 64),
    useProfile: data?.useProfile !== false,
  };
}

// Credits (src/ai/credits.js): Material, Bilder und Stil-Analyse belasten die Anbieter deutlich mehr als Reime oder Hooks.
const HEAVY_MODES = new Set(["STIL_ANALYSE", "MATERIAL_AUSWERTEN", "BILD"]);
function coWriterCreditCost(request) {
  const material = request?.material || {};
  const hasMaterial = Boolean(material.notes || material.images?.length || material.audio?.length);
  return HEAVY_MODES.has(request?.mode) || hasMaterial ? CREDIT_COSTS.cowriterHeavy : CREDIT_COSTS.cowriterLight;
}

function profileText(result) {
  return [...result.ergebnis, result.hinweise].filter(Boolean).join("\n").slice(0, 4000);
}

function createCoWriterHandler({generate, describeImage, transcribe, profileStore, logger}) {
  return async function handleCoWriter({uid, request}) {
    if (request.action === "profile") return {profile: await profileStore.read(uid)};
    if (request.action === "clear_profile") {
      await profileStore.clear(uid);
      return {profile: null};
    }
    const stored = request.useProfile && request.mode !== "STIL_ANALYSE" ? await profileStore.read(uid) : null;
    const material = await prepareCoWriterMaterial(request.material, {describeImage, transcribe, logger});
    if (request.mode === "BILD" && !material.hasVisual) {
      const error = new CoWriterInputError("Das Bild konnte gerade nicht gelesen werden. Bitte gleich noch einmal.");
      error.retryable = true;
      throw error;
    }
    const messages = composeCoWriterMessages({
      mode: request.mode,
      input: request.mode === "STIL_ANALYSE" ? [request.input, request.material.notes].filter(Boolean).join("\n\n") : request.input,
      styleProfile: stored?.text || "", material: material.text, bpm: request.bpm, bars: request.bars,
    });
    let result = null;
    let lastReason = "unknown";
    for (let attempt = 1; attempt <= MAX_ATTEMPTS && !result; attempt += 1) {
      try {
        const raw = await generate({messages, maxOutputTokens: OUTPUT_TOKENS, temperature: TEMPERATURE});
        result = parseCoWriterResult(raw, request.mode);
      } catch (error) {
        lastReason = error instanceof Error ? error.message : "unknown";
        logger?.warn?.("Co-Writer generation failed.", {attempt, mode: request.mode, reason: lastReason});
        if (lastReason === "freellm_text_context_limit") break;
      }
    }
    if (!result) {
      const failure = new Error("cowriter_unavailable");
      failure.reason = lastReason;
      throw failure;
    }
    let profile = stored;
    if (request.mode === "STIL_ANALYSE") profile = await profileStore.write(uid, profileText(result));
    return {...result, profile, missingMaterial: material.missing, usedProfile: Boolean(stored?.text)};
  };
}

module.exports = {createCoWriterHandler, normalizeCoWriterRequest, coWriterCreditCost, CoWriterInputError, ACTIONS};
