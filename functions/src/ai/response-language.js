"use strict";

// Antwortsprache der KI (05.12.2026): Die Apps senden ihre UI-Sprache als `appLanguage`. Ohne gültigen Wert
// bleibt alles wie bisher (Deutsch als Standard, im Chat die Sprache des Nutzers). Reine Textregeln – kein SDK.

const LANGUAGE_NAMES = Object.freeze({
  de: "Deutsch",
  en: "Englisch (English)",
  es: "Spanisch (español)",
  fr: "Französisch (français)",
  it: "Italienisch (italiano)",
  ja: "Japanisch (日本語)",
  nl: "Niederländisch (Nederlands)",
  pl: "Polnisch (polski)",
  pt: "Portugiesisch (português)",
  tr: "Türkisch (Türkçe)",
});

/** "pt-BR", "ja_JP", "EN" → "pt", "ja", "en"; unbekannte oder leere Werte → "". */
function normalizeAppLanguage(value) {
  if (typeof value !== "string") return "";
  const code = value.trim().toLowerCase().split(/[-_]/)[0];
  return Object.prototype.hasOwnProperty.call(LANGUAGE_NAMES, code) ? code : "";
}

/** Anweisungszeile für den Systemprompt; leer, wenn keine App-Sprache bekannt ist. */
function responseLanguageLine(appLanguage, {subject = "Antworte"} = {}) {
  const code = normalizeAppLanguage(appLanguage);
  if (!code) return "";
  return `Sprache: Die App des Nutzers ist auf ${LANGUAGE_NAMES[code]} eingestellt. ${subject} auf ${LANGUAGE_NAMES[code]}, ` +
    "außer der Nutzer schreibt erkennbar in einer anderen Sprache oder wünscht ausdrücklich eine andere – dann in dieser.";
}

// Feste „Antworte auf Deutsch“-Vorgaben (Standardprompts und vom Owner gespeicherte Prompts) würden der
// App-Sprache widersprechen; sie werden nur ersetzt, wenn eine andere App-Sprache bekannt ist.
const FIXED_GERMAN = /Antworte auf Deutsch\b/g;

/** Hängt die Sprachzeile an einen Systemtext an und neutralisiert widersprechende Deutsch-Vorgaben. */
function withResponseLanguage(systemText, appLanguage, options) {
  const text = String(systemText || "");
  const line = responseLanguageLine(appLanguage, options);
  if (!line) return text;
  const neutral = normalizeAppLanguage(appLanguage) === "de" ? text :
    text.replace(FIXED_GERMAN, "Antworte in der unten genannten Sprache");
  return [neutral.trim(), line].filter(Boolean).join("\n\n");
}

/** Dasselbe für eine Chat-Nachrichtenliste: wirkt auf die erste System-Nachricht. */
function withResponseLanguageMessages(messages, appLanguage, options) {
  if (!Array.isArray(messages) || !responseLanguageLine(appLanguage, options)) return messages;
  let applied = false;
  return messages.map((message) => {
    if (applied || message?.role !== "system") return message;
    applied = true;
    return {...message, content: withResponseLanguage(message.content, appLanguage, options)};
  });
}

module.exports = {LANGUAGE_NAMES, normalizeAppLanguage, responseLanguageLine, withResponseLanguage,
  withResponseLanguageMessages};
