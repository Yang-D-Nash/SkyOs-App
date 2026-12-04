"use strict";

// Co-Writer-Bibliothek „Dein Gedächtnis“ (Owner 04.12.2026): eigene Texte, Ideen, Notizen, Szenen pro Person.
// Reine Regeln – kein SDK, kein Netzwerk. Medien werden nie gespeichert, nur Text.
// Auswahl pro Anfrage ohne zusätzlichen KI-Aufruf: Wort-/Tag-Überschneidung plus Aktualität.

const {isCreditUnlimitedPlan} = require("../ai/credits");

const LIBRARY_LIMITS = Object.freeze({free: 25, creator: 250, studio: 1000});
const ENTRY_TYPES = Object.freeze(["text", "idea", "note", "transcript", "scene"]);
const TITLE_MAX = 80;
const TEXT_MAX = 4000;
const TAG_MAX = 30;
const TAGS_MAX = 8;
const SELECT_MAX_ENTRIES = 6;
const SELECT_MAX_CHARS = 6000;
const ID_PATTERN = /^[A-Za-z0-9_-]{6,64}$/;

// Häufige Füllwörter zählen nicht als Überschneidung.
const STOPWORDS = new Set(("aber alle alles also auch auf aus bei bin bis bist da das dass dem den der des die dir " +
  "doch du ein eine einem einen einer es für hab habe hat ich ihr im in ist ja kein mal man mein meine mich mir mit " +
  "nach nicht noch nur oder ohne sich sie sind so über um und uns von vor war was weil wenn wie wir wird zu zum zur " +
  "the and you for with this that").split(" "));

class LibraryInputError extends Error {
  constructor(message, code = "invalid-argument") {
    super(message);
    this.name = "LibraryInputError";
    this.code = code;
  }
}

// null = unbegrenzt (Owner, Crew).
function libraryLimitFor(plan) {
  if (isCreditUnlimitedPlan(plan)) return null;
  return LIBRARY_LIMITS[plan] || LIBRARY_LIMITS.free;
}

function libraryFullMessage(limit) {
  return `Deine Bibliothek ist voll (${limit} Einträge in deinem Tarif). Lösche alte Einträge oder wechsle den Tarif.`;
}

function clean(value, max) {
  if (typeof value !== "string") return "";
  // eslint-disable-next-line no-control-regex
  return value.replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/g, "").trim().slice(0, max);
}

function normalizeTag(value) {
  return clean(value, TAG_MAX).replace(/^#+/, "").toLowerCase();
}

function normalizeLibraryEntry(data = {}) {
  const text = clean(data.text, TEXT_MAX);
  if (!text) throw new LibraryInputError("Der Eintrag ist leer.");
  const id = data.id == null || data.id === "" ? null : data.id;
  if (id !== null && (typeof id !== "string" || !ID_PATTERN.test(id))) throw new LibraryInputError("Ungültiger Eintrag.");
  const type = ENTRY_TYPES.includes(data.type) ? data.type : "text";
  const title = clean(data.title, TITLE_MAX) || text.split("\n")[0].slice(0, TITLE_MAX);
  const tags = [...new Set((Array.isArray(data.tags) ? data.tags : []).map(normalizeTag).filter(Boolean))].slice(0, TAGS_MAX);
  return {id, type, title, text, tags};
}

function words(value) {
  return String(value || "").toLowerCase()
    .split(/[^a-zäöüß0-9]+/i)
    .filter(word => word.length >= 3 && !STOPWORDS.has(word));
}

// Wählt höchstens 6 Einträge / 6.000 Zeichen, die zur Anfrage passen. Ohne Treffer: nichts (kein Rauschen im Prompt).
function selectLibraryEntries(entries = [], {query = "", tags = [], now = Date.now(),
  maxEntries = SELECT_MAX_ENTRIES, maxChars = SELECT_MAX_CHARS} = {}) {
  const queryWords = new Set(words(query));
  const queryTags = new Set([...tags.map(normalizeTag), ...queryWords]);
  if (!queryWords.size && !queryTags.size) return [];
  const scored = entries.map(entry => {
    const entryWords = new Set(words(`${entry.title} ${entry.text}`));
    let score = 0;
    for (const word of queryWords) if (entryWords.has(word)) score += 1;
    for (const tag of entry.tags || []) if (queryTags.has(tag)) score += 3;
    const ageDays = Math.max(0, (now - Number(entry.updatedAt || 0)) / 86_400_000);
    return {entry, score: score > 0 ? score + Math.max(0, 1 - ageDays / 180) : 0};
  }).filter(item => item.score > 0);
  scored.sort((a, b) => b.score - a.score);
  const selected = [];
  let used = 0;
  for (const {entry} of scored) {
    if (selected.length >= maxEntries) break;
    const size = entry.title.length + entry.text.length + 20;
    if (used + size > maxChars) continue;
    selected.push(entry);
    used += size;
  }
  return selected;
}

const TYPE_LABELS = Object.freeze({text: "Eigener Text", idea: "Idee", note: "Notiz", transcript: "Transkript", scene: "Szene"});

function composeLibraryMaterial(entries = []) {
  if (!entries.length) return "";
  return "AUS DEINER BIBLIOTHEK (eigene Texte und Ideen des Nutzers)\n" + entries
    .map(entry => `[${TYPE_LABELS[entry.type] || "Eintrag"}] ${entry.title}${entry.tags?.length ? ` (#${entry.tags.join(" #")})` : ""}\n${entry.text}`)
    .join("\n\n");
}

function presentLibraryEntry(id, data = {}) {
  return {
    id,
    type: ENTRY_TYPES.includes(data.type) ? data.type : "text",
    title: String(data.title || ""),
    text: String(data.text || ""),
    tags: Array.isArray(data.tags) ? data.tags.filter(tag => typeof tag === "string").slice(0, TAGS_MAX) : [],
    updatedAt: Number(data.updatedAtMs || 0),
  };
}

module.exports = {
  LIBRARY_LIMITS,
  ENTRY_TYPES,
  TITLE_MAX,
  TEXT_MAX,
  TAGS_MAX,
  SELECT_MAX_ENTRIES,
  SELECT_MAX_CHARS,
  LibraryInputError,
  libraryLimitFor,
  libraryFullMessage,
  normalizeLibraryEntry,
  selectLibraryEntries,
  composeLibraryMaterial,
  presentLibraryEntry,
};
