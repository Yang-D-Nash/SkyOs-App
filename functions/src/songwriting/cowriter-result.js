"use strict";

// Liest die JSON-Antwort des Co-Writers robust: Denktext (<think>…</think>), Code-Zäune und Text um das JSON
// herum werden entfernt; nur Strings kommen durch, Längen sind begrenzt. Ungültig → Fehler, damit der
// Aufrufer einmal neu erzeugen kann statt Müll an die App zu geben.
const {MODES} = require("./cowriter-prompt");

const MAX_ITEMS = 40;
const MAX_ITEM_CHARS = 600;
const MAX_TAGS = 16;
const MAX_TAG_CHARS = 40;
const MAX_HINT_CHARS = 1200;

function firstJsonObject(text) {
  const start = text.indexOf("{");
  if (start < 0) return "";
  let depth = 0;
  let inString = false;
  let escaped = false;
  for (let i = start; i < text.length; i += 1) {
    const char = text[i];
    if (inString) {
      if (escaped) escaped = false;
      else if (char === "\\") escaped = true;
      else if (char === "\"") inString = false;
      continue;
    }
    if (char === "\"") inString = true;
    else if (char === "{") depth += 1;
    else if (char === "}") {
      depth -= 1;
      if (depth === 0) return text.slice(start, i + 1);
    }
  }
  return "";
}

function itemText(item) {
  if (typeof item === "string") return item;
  if (item && typeof item === "object") {
    // Manche Modelle liefern {zeile: …} oder {text: …, hinweis: …} – auf eine lesbare Zeile falten.
    const values = Object.values(item).filter(value => typeof value === "string" && value.trim());
    return values.join(" – ");
  }
  return typeof item === "number" ? String(item) : "";
}

function bounded(value, limit) {
  const text = value.replace(/\s+\n/g, "\n").trim();
  return text.length > limit ? `${text.slice(0, limit)}…` : text;
}

function parseCoWriterResult(raw, expectedMode) {
  const cleaned = String(raw || "")
      .replace(/<think>[\s\S]*?<\/think>/gi, "")
      .replace(/```(?:json)?/gi, "");
  const json = firstJsonObject(cleaned);
  if (!json) throw new Error("cowriter_result_invalid");
  let data;
  try {
    data = JSON.parse(json);
  } catch {
    throw new Error("cowriter_result_invalid");
  }
  const list = Array.isArray(data?.ergebnis) ? data.ergebnis : [];
  const ergebnis = list.map(itemText).map(text => bounded(text, MAX_ITEM_CHARS)).filter(Boolean).slice(0, MAX_ITEMS);
  const hinweise = typeof data?.hinweise === "string" ? bounded(data.hinweise, MAX_HINT_CHARS) : "";
  if (!ergebnis.length && !hinweise) throw new Error("cowriter_result_invalid");
  const tags = (Array.isArray(data?.tags) ? data.tags : [])
      .map(itemText).map(tag => bounded(tag.replace(/^#/, ""), MAX_TAG_CHARS)).filter(Boolean).slice(0, MAX_TAGS);
  const modus = MODES.includes(data?.modus) ? data.modus : expectedMode;
  return {modus, ergebnis, tags, hinweise};
}

module.exports = {parseCoWriterResult, firstJsonObject};
