"use strict";

// Vorlage für die Einzelpflege (Stand 05.12.2026). Nur öffentliche Künstlernamen und der dokumentierte
// Projektbezug: keine Bilder, Links, Dateipfade oder Prüfsummen. Alles startet als Entwurf ("draft") und
// ohne Referenzbild. Freigeben kann nur der Owner, Person für Person, nach eigenem Upload.
// Yang D. Nash ist der Pilot. Die Vorlage legt nur fehlende Einträge an und überschreibt nie etwas.
const PERSONA_SEED = Object.freeze([
  {displayName: "Yang D. Nash", aliases: ["Nash", "Yang D.Nash"], role: "artist",
    creditNote: "App-Artist · Baddest", ownerNote: "Pilot. Frontal und Dreiviertel lokal gesichtet."},
  {displayName: "JANNO", aliases: [], role: "artist", creditNote: "App-Artist · Jeden Tag",
    ownerNote: "Kandidat: Frontal lokal gesichtet."},
  {displayName: "MAVE040", aliases: ["MAVE"], role: "artist", referenceKind: "wardrobe",
    creditNote: "App-Artist · Crumble, Geschichten vom Leben",
    ownerNote: "Nur Outfit-Referenz (maskiert), kein Gesichtsfoto. Gesichtsreferenz offen."},
  {displayName: "TangaJoe007", aliases: ["Tangajoe", "Atagge"], role: "artist",
    creditNote: "Mitternacht, Project X", ownerNote: "Kandidat: Gesicht lokal, zweiter Winkel offen."},
  {displayName: "DANGU", aliases: ["DANGU61"], role: "artist", creditNote: "App-Artist · Moon Rocks",
    ownerNote: "Eingeschränkt: nur dunkler Videoframe als Reserve."},
  {displayName: "ThaDude", aliases: [], role: "artist", creditNote: "Release-Metadaten, Nash-Reel",
    ownerNote: "Kandidat: Frontal und Dreiviertel lokal gesichtet."},
  {displayName: "Adnan", aliases: [], role: "artist", creditNote: "Alibi · Anime-Projekt",
    ownerNote: "Kandidat: Gesicht aus Produktionsfoto, Live-Dreiviertel als Reserve."},
  {displayName: "j3rry", aliases: ["J3r-ry"], role: "artist", creditNote: "Alibi · Anime-Projekt",
    ownerNote: "Kandidat: Originalporträt, zweite Perspektive offen."},
  {displayName: "Kazzal", aliases: [], role: "artist", creditNote: "RawSeason",
    ownerNote: "Kandidat: Frontal und seitlich aus RawSeason."},
  {displayName: "DACO27", aliases: ["Daco27"], role: "artist", creditNote: "Cypher, RawSeason",
    ownerNote: "Eingeschränkt: Sonnenbrille verdeckt die Augen."},
  {displayName: "NICMA MUSIC", aliases: ["NICMA"], role: "producer",
    creditNote: "Produktion: Jeden Tag, Geschichten vom Leben, Doppeltes Kaliber", ownerNote: "Einzelbild offen."},
  {displayName: "FiRa Beatz", aliases: ["FiRa"], role: "producer", creditNote: "Produktion: Realtalk, Zweifel",
    ownerNote: "Einzelbild offen."},
  {displayName: "Ray Joker", aliases: [], role: "artist", creditNote: "Jungs auf ner Bank, Alles was war",
    ownerNote: "Einzelbild offen."},
]);

module.exports = {PERSONA_SEED};
