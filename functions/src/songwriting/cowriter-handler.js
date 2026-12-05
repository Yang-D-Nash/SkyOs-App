"use strict";

// Ablauf einer Co-Writer-Anfrage (nach Zugangs-/Kontingentprüfung durch den Aufrufer):
// Eingabe prüfen → Stil-Profil laden → Material aufbereiten → FreeLLMAPI → JSON lesen → bei STIL_ANALYSE
// Profil speichern. Alle IO-Wege kommen als Abhängigkeiten herein, damit dieses Modul ohne SDK testbar bleibt.
const {MODES, composeCoWriterMessages, MAX_INPUT_CHARS} = require("./cowriter-prompt");
const {normalizeAppLanguage} = require("../ai/response-language");
const {parseCoWriterResult} = require("./cowriter-result");
const {prepareCoWriterMaterial, MAX_IMAGES, MAX_AUDIO, MAX_NOTES_CHARS} = require("./cowriter-material");
const {CREDIT_COSTS} = require("../ai/credits");
const {LibraryInputError, libraryLimitFor, normalizeLibraryEntry, selectLibraryEntries, composeLibraryMaterial} =
  require("./cowriter-library");

const ACTIONS = Object.freeze(["generate", "profile", "clear_profile", "save_profile",
  "library_list", "library_save", "library_delete", "library_clear"]);
// Auswahl pro Anfrage nur aus den jüngsten Einträgen – begrenzt Lesezugriffe pro Co-Writer-Aufruf.
const LIBRARY_SELECTION_POOL = 200;
const PROFILE_MAX = 4000;
const MAX_MEDIA_CHARS = 8_500_000; // Base64 gesamt, bleibt unter dem 10-MB-Limit eines Callables.
// Owner 05.12.2026: wie der Chat volle Länge (4.096 statt 2.048), damit lange Texte und Feedback nicht abbrechen.
const OUTPUT_TOKENS = 4096;
const TEMPERATURE = 0.85;
const MAX_ATTEMPTS = 2;
// Zeitbudget ab Anfrage-Beginn (inkl. Bild/Audio), unter den 180 s von `songwritingCoWriter` und der Apps.
// Ein Versuch darf bis zu 120 s laufen; ein zweiter startet nur, wenn noch mindestens 30 s übrig sind.
const GENERATION_DEADLINE_MS = 165_000;
const ATTEMPT_MAX_MS = 120_000;
const ATTEMPT_MIN_MS = 30_000;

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
  if (action === "save_profile") {
    const text = typeof data?.text === "string" ? data.text.trim().slice(0, PROFILE_MAX) : "";
    if (!text) throw new CoWriterInputError("Das Profil ist leer. Zum Entfernen „Stil löschen“ nutzen.");
    return {action, text};
  }
  if (action === "library_save") {
    try {
      return {action, entry: normalizeLibraryEntry(data?.entry || {})};
    } catch (error) {
      if (error instanceof LibraryInputError) throw new CoWriterInputError(error.message);
      throw error;
    }
  }
  if (action === "library_delete") {
    const id = typeof data?.id === "string" && /^[A-Za-z0-9_-]{6,64}$/.test(data.id) ? data.id : "";
    if (!id) throw new CoWriterInputError("Ungültiger Eintrag.");
    return {action, id};
  }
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
    useLibrary: data?.useLibrary !== false,
    appLanguage: normalizeAppLanguage(data?.appLanguage),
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

function createCoWriterHandler({generate, describeImage, transcribe, profileStore, libraryStore = null, logger,
  now = () => Date.now()}) {
  return async function handleCoWriter({uid, request, plan = "free"}) {
    const startedAt = now();
    if (request.action === "profile") return {profile: await profileStore.read(uid)};
    if (request.action === "clear_profile") {
      await profileStore.clear(uid);
      return {profile: null};
    }
    if (request.action === "save_profile") return {profile: await profileStore.write(uid, request.text)};
    if (request.action.startsWith("library_")) return handleLibrary({uid, request, plan, libraryStore});
    const isStyle = request.mode === "STIL_ANALYSE";
    // Stil-Analyse liest das bisherige Profil, um es fortzuschreiben statt zu überschreiben.
    const stored = request.useProfile || isStyle ? await profileStore.read(uid) : null;
    const [material, library] = await Promise.all([
      prepareCoWriterMaterial(request.material, {describeImage, transcribe, logger}),
      request.useLibrary && !isStyle && libraryStore ?
        libraryStore.list(uid, {limit: LIBRARY_SELECTION_POOL}).catch(error => {
          logger?.warn?.("Co-Writer library read failed.", {reason: error instanceof Error ? error.message : "unknown"});
          return [];
        }) : [],
    ]);
    const usedLibrary = selectLibraryEntries(library, {query: [request.input, request.material.notes].join(" ")});
    if (request.mode === "BILD" && !material.hasVisual) {
      const error = new CoWriterInputError("Das Bild konnte gerade nicht gelesen werden. Bitte gleich noch einmal.");
      error.retryable = true;
      throw error;
    }
    const messages = composeCoWriterMessages({
      mode: request.mode,
      input: request.mode === "STIL_ANALYSE" ? [request.input, request.material.notes].filter(Boolean).join("\n\n") : request.input,
      styleProfile: stored?.text || "", bpm: request.bpm, bars: request.bars, profileUpdate: isStyle,
      material: [material.text, composeLibraryMaterial(usedLibrary)].filter(Boolean).join("\n\n"),
      appLanguage: request.appLanguage,
    });
    let result = null;
    let lastReason = "unknown";
    for (let attempt = 1; attempt <= MAX_ATTEMPTS && !result; attempt += 1) {
      const remaining = GENERATION_DEADLINE_MS - (now() - startedAt);
      if (remaining < ATTEMPT_MIN_MS) {
        if (attempt === 1) lastReason = "cowriter_deadline";
        break;
      }
      try {
        const raw = await generate({messages, maxOutputTokens: OUTPUT_TOKENS, temperature: TEMPERATURE,
          timeoutMs: Math.min(ATTEMPT_MAX_MS, remaining)});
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
    if (isStyle) profile = await profileStore.write(uid, profileText(result));
    return {...result, profile, missingMaterial: material.missing, usedProfile: !isStyle && Boolean(stored?.text),
      usedLibrary: usedLibrary.map(entry => ({id: entry.id, title: entry.title}))};
  };
}

async function handleLibrary({uid, request, plan, libraryStore}) {
  if (!libraryStore) throw new CoWriterInputError("Die Bibliothek ist gerade nicht verfügbar.");
  const limit = libraryLimitFor(plan);
  switch (request.action) {
    case "library_list":
      return {entries: await libraryStore.list(uid), limit};
    case "library_save":
      return {entry: await libraryStore.save(uid, request.entry, limit), limit};
    case "library_delete":
      await libraryStore.remove(uid, request.id);
      return {deleted: true};
    case "library_clear":
      await libraryStore.clear(uid);
      return {entries: [], limit};
    default:
      throw new CoWriterInputError("Unbekannte Aktion.");
  }
}

module.exports = {createCoWriterHandler, normalizeCoWriterRequest, coWriterCreditCost, CoWriterInputError, ACTIONS,
  OUTPUT_TOKENS, GENERATION_DEADLINE_MS, ATTEMPT_MAX_MS};
