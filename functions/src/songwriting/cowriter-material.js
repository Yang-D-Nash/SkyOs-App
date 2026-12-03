"use strict";

// Bereitet {MATERIAL} auf: Notizen als Text, Bilder/Video-Standbilder als Szenenbeschreibung, Sprachmemos/
// Video-Ton als Transkript. Medien gehen nur an die übergebenen Funktionen (FreeLLMAPI) und werden nicht
// gespeichert. Fällt ein einzelnes Stück aus, bleibt der Rest nutzbar; die App erfährt, was fehlte.

const MAX_NOTES_CHARS = 8000;
const MAX_IMAGES = 4;
const MAX_AUDIO = 2;
const IMAGE_INSTRUCTION =
  "Beschreibe dieses Bild für eine Rap-Texterin: Ort, Licht, Stimmung, Farben, auffällige Details und Gegenstände. " +
  "Keine Namen oder Identitäten von Personen erraten, keine Texte im Bild wörtlich abschreiben, wenn sie private Daten zeigen. " +
  "Höchstens 120 Wörter, Deutsch.";

function describedLabel(item, index) {
  return item.source === "video" ? `Video-Standbild ${index + 1}` : `Bild ${index + 1}`;
}

async function prepareCoWriterMaterial({notes = "", images = [], audio = []}, {describeImage, transcribe, logger}) {
  const sections = [];
  const missing = [];
  const trimmedNotes = typeof notes === "string" ? notes.trim().slice(0, MAX_NOTES_CHARS) : "";
  if (trimmedNotes) sections.push(`NOTIZEN\n${trimmedNotes}`);

  const imageJobs = images.slice(0, MAX_IMAGES).map(async (item, index) => {
    try {
      const text = await describeImage({imageBase64: item.data, mimeType: item.mimeType, instruction: IMAGE_INSTRUCTION});
      return `${describedLabel(item, index).toUpperCase()}\n${text}`;
    } catch (error) {
      logger?.warn?.("Co-Writer image description failed.", {reason: error instanceof Error ? error.message : "unknown"});
      missing.push(describedLabel(item, index));
      return "";
    }
  });
  const audioJobs = audio.slice(0, MAX_AUDIO).map(async (item, index) => {
    const label = item.source === "video" ? `Video-Ton ${index + 1}` : `Sprachmemo ${index + 1}`;
    try {
      const text = await transcribe({audioBase64: item.data, mimeType: item.mimeType});
      return `TRANSKRIPT ${label.toUpperCase()}\n${text}`;
    } catch (error) {
      logger?.warn?.("Co-Writer transcription failed.", {reason: error instanceof Error ? error.message : "unknown"});
      missing.push(label);
      return "";
    }
  });
  const prepared = await Promise.all([...imageJobs, ...audioJobs]);
  sections.push(...prepared.filter(Boolean));
  return {text: sections.join("\n\n"), missing, hasVisual: prepared.slice(0, imageJobs.length).some(Boolean)};
}

module.exports = {prepareCoWriterMaterial, MAX_IMAGES, MAX_AUDIO, MAX_NOTES_CHARS};
