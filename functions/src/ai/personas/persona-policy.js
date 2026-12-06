"use strict";

// Regeln der Personen-Auswahl für die Bild-KI (reine Logik, kein Firebase- oder Anbieter-Zugriff).
//
// Drei Dinge bleiben getrennt:
//   - App-Profil:     artistId (Artist-Seite im Katalog, optional)
//   - Projektcredit:  role + creditNote (nur Beschreibung, keine Freigabe)
//   - Bildfreigabe:   status "approved" + hinterlegte Referenz (Gesicht oder, bei Maskenträgern, Maske/Outfit)
// Credits, Links oder Bildkandidaten allein geben nie frei. Nur der Owner setzt "approved".
const crypto = require("node:crypto");
const {z} = require("zod");

const PERSONA_ID_PATTERN = /^(artist|person)-[A-Za-z0-9][A-Za-z0-9_-]{1,72}$/;
const ARTIST_ID_PATTERN = /^[A-Za-z0-9][A-Za-z0-9_-]{0,71}$/;
const STATUSES = Object.freeze(["draft", "approved", "blocked"]);
const AUDIENCES = Object.freeze(["owner", "team", "everyone"]);
const ROLES = Object.freeze(["artist", "producer", "crew", "other"]);
const REFERENCE_KINDS = Object.freeze(["face", "wardrobe"]);
// Mehrere Fotos derselben Person (Best Practice für Gesichtstreue): frontal ist Pflicht und liefert das
// Vorschaubild; die übrigen Winkel sind optional und kommen zusammen mit frontal auf ein Referenzblatt.
const REFERENCE_SLOTS = Object.freeze(["front", "left", "right", "profile", "body"]);
const TRAITS_MAX_CHARS = 300;
const REFERENCE_MAX_BYTES = 4 * 1024 * 1024;
const PREVIEW_MAX_BYTES = 256 * 1024;
const SCENE_MAX_CHARS = 1500;
// Nur Server und Admin-SDK: storage.rules verweigert diesen Pfad jedem Client.
const STORAGE_ROOT = "private/aiPersonaReferences";
const COLLECTION = "aiPersonaReferences";

class PersonaInputError extends Error {
  constructor(reason, message, code = "invalid-argument") {
    super(message);
    this.name = "PersonaInputError";
    this.reason = reason;
    this.code = code;
  }
}

function slugify(value) {
  return String(value || "")
      .normalize("NFKD").replace(/[̀-ͯ]/g, "")
      .toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "").slice(0, 48);
}

/** Stabile ID: aus dem App-Katalog, wenn ein Artist-Profil verknüpft ist, sonst eigene Personen-ID. */
function personaIdFor({artistId, displayName}) {
  if (typeof artistId === "string" && ARTIST_ID_PATTERN.test(artistId)) return `artist-${artistId}`;
  const slug = slugify(displayName);
  if (slug.length < 2) throw new PersonaInputError("persona_name_invalid", "Bitte einen gültigen Namen eingeben.");
  return `person-${slug}`;
}

const nameSchema = z.string().trim().min(1).max(80);
const aliasesSchema = z.array(z.string().trim().min(1).max(60)).max(8).default([]);
const revisionSchema = z.number().int().min(0).max(1_000_000);
const personaIdSchema = z.string().trim().regex(PERSONA_ID_PATTERN);

const manageSchema = z.discriminatedUnion("action", [
  z.object({action: z.literal("list")}),
  z.object({action: z.literal("seedDrafts")}),
  z.object({
    action: z.literal("upsert"),
    personaId: personaIdSchema.optional(),
    expectedRevision: revisionSchema.optional(),
    displayName: nameSchema,
    aliases: aliasesSchema,
    artistId: z.string().trim().regex(ARTIST_ID_PATTERN).nullable().optional(),
    role: z.enum(ROLES).default("artist"),
    creditNote: z.string().trim().max(200).default(""),
    referenceKind: z.enum(REFERENCE_KINDS).default("face"),
    audience: z.enum(AUDIENCES).default("owner"),
    ownerNote: z.string().trim().max(500).default(""),
    // Optional: ältere App-Versionen kennen das Feld nicht und dürfen es beim Speichern nicht leeren.
    traits: z.string().trim().max(TRAITS_MAX_CHARS).optional(),
  }),
  z.object({
    action: z.literal("uploadReference"),
    personaId: personaIdSchema,
    expectedRevision: revisionSchema,
    slot: z.enum(REFERENCE_SLOTS).default("front"),
    referenceBase64: z.string().min(16).max(Math.ceil(REFERENCE_MAX_BYTES * 4 / 3) + 8),
    // Nur für "front" nötig (Vorschaubild in Auswahl und Verwaltung).
    previewBase64: z.string().min(16).max(Math.ceil(PREVIEW_MAX_BYTES * 4 / 3) + 8).optional(),
  }),
  z.object({
    action: z.literal("clearReference"),
    personaId: personaIdSchema,
    expectedRevision: revisionSchema,
    // Ohne Feld: alle Fotos entfernen (bisheriges Verhalten).
    slot: z.enum(REFERENCE_SLOTS).optional(),
  }),
  z.object({
    action: z.literal("setStatus"),
    personaId: personaIdSchema,
    expectedRevision: revisionSchema,
    status: z.enum(STATUSES),
  }),
  z.object({action: z.literal("archive"), personaId: personaIdSchema, expectedRevision: revisionSchema}),
]);

function parseManageRequest(data) {
  const parsed = manageSchema.safeParse(data);
  if (!parsed.success) throw new PersonaInputError("persona_request_invalid", "Die Eingabe ist unvollständig oder ungültig.");
  const value = parsed.data;
  if (value.action === "uploadReference" && value.slot === "front" && !value.previewBase64) {
    throw new PersonaInputError("persona_request_invalid", "Die Eingabe ist unvollständig oder ungültig.");
  }
  if (value.aliases) {
    const seen = new Set();
    value.aliases = value.aliases.filter(alias => {
      const key = alias.toLocaleLowerCase("de");
      if (seen.has(key) || key === value.displayName.toLocaleLowerCase("de")) return false;
      seen.add(key);
      return true;
    });
  }
  return value;
}

function sniffImage(buffer) {
  if (buffer.length > 3 && buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff) return "image/jpeg";
  if (buffer.length > 8 && buffer.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]))) {
    return "image/png";
  }
  return null;
}

/** Prüft ein hochgeladenes Bild (nur JPEG/PNG, Größenlimit). Gibt Buffer, Typ und SHA-256 zurück. */
function decodeImage(base64, maxBytes) {
  const text = String(base64 || "").replace(/^data:[^,]*,/, "");
  if (!/^[A-Za-z0-9+/=\s]+$/.test(text)) {
    throw new PersonaInputError("persona_image_invalid", "Das Bild konnte nicht gelesen werden.");
  }
  const buffer = Buffer.from(text, "base64");
  const mimeType = sniffImage(buffer);
  if (!mimeType) throw new PersonaInputError("persona_image_invalid", "Bitte ein JPEG- oder PNG-Bild wählen.");
  if (buffer.length > maxBytes) throw new PersonaInputError("persona_image_too_large", "Das Bild ist zu groß.");
  return {buffer, mimeType, sha256: crypto.createHash("sha256").update(buffer).digest("hex")};
}

const validReference = ref => Boolean(ref && typeof ref.path === "string" && ref.path && typeof ref.sha256 === "string" &&
  ref.sha256);

/**
 * Hinterlegte Fotos je Winkel, in fester Reihenfolge. Ältere Einträge haben nur `reference` (ein Foto):
 * das gilt als frontal, bis ein neues Frontalfoto es ersetzt.
 */
function referenceSlots(persona) {
  const stored = persona?.references && typeof persona.references === "object" ? persona.references : {};
  const slots = {};
  for (const slot of REFERENCE_SLOTS) {
    if (validReference(stored[slot])) slots[slot] = stored[slot];
  }
  if (!slots.front && validReference(persona?.reference)) slots.front = persona.reference;
  return slots;
}

/**
 * Freigabe nur mit vorhandener Frontalreferenz. Bildart "wardrobe" ist für Personen, die immer Maske tragen
 * (Owner 06.12.2026, z. B. MAVE040): freigebbar, das Bildmodell zeigt dann nie ein Gesicht.
 */
function approvalBlocker(persona) {
  if (persona.archived === true) return "persona_archived";
  if (!REFERENCE_KINDS.includes(persona.referenceKind)) return "persona_reference_not_face";
  if (!referenceSlots(persona).front || !persona.preview?.path) return "persona_reference_missing";
  return null;
}

function canView(persona, viewer) {
  if (!viewer) return false;
  if (viewer.isOwner === true) return true;
  if (persona.audience === "everyone") return true;
  return persona.audience === "team" && viewer.isTeam === true;
}

/** Für die App sichtbar und auswählbar: freigegeben, nicht archiviert, Gesichtsreferenz da, Zielgruppe passt. */
function isSelectable(persona, viewer) {
  return persona?.status === "approved" && approvalBlocker(persona) === null && canView(persona, viewer);
}

function presentOwnerPersona(id, data) {
  return {
    personaId: id,
    revision: Number(data.revision) || 0,
    displayName: data.displayName || "",
    aliases: Array.isArray(data.aliases) ? data.aliases : [],
    artistId: data.artistId || null,
    role: ROLES.includes(data.role) ? data.role : "other",
    creditNote: data.creditNote || "",
    referenceKind: REFERENCE_KINDS.includes(data.referenceKind) ? data.referenceKind : "face",
    audience: AUDIENCES.includes(data.audience) ? data.audience : "owner",
    status: STATUSES.includes(data.status) ? data.status : "draft",
    archived: data.archived === true,
    ownerNote: data.ownerNote || "",
    traits: typeof data.traits === "string" ? data.traits : "",
    hasReference: Boolean(referenceSlots(data).front),
    referenceSlots: Object.keys(referenceSlots(data)),
    referenceSha256: referenceSlots(data).front?.sha256 || null,
    approvalBlocker: approvalBlocker(data),
    updatedAtMs: Number(data.updatedAtMs) || 0,
  };
}

/** Prüft nur die Szene (vor der Kontingent-Buchung); der volle Auftrag entsteht erst mit der Referenz. */
function personaScene(scene) {
  const text = String(scene || "").trim().slice(0, SCENE_MAX_CHARS);
  if (!text) throw new PersonaInputError("persona_scene_missing", "Bitte die Szene beschreiben.");
  return text;
}

/**
 * Auftrag an das Bearbeitungsmodell. Die Person kommt aus dem Referenzbild (bei mehreren Fotos: einem
 * Referenzblatt), die Szene vom Nutzer, die Merkmale vom Owner. Englisch, weil die Bildmodelle Anweisungen auf
 * Englisch am zuverlässigsten befolgen; Szene und Merkmale bleiben in der Sprache, in der sie geschrieben sind.
 */
function composePersonaEditPrompt(scene, {traits = "", photoCount = 1, referenceKind = "face"} = {}) {
  const text = personaScene(scene);
  const traitText = String(traits || "").trim().slice(0, TRAITS_MAX_CHARS);
  const source = photoCount > 1 ? [
    `The input image is a reference sheet: ${photoCount} photos of the same real person from different angles.`,
    "Use the sheet only to learn this person's identity. Create ONE new single photo of this person.",
    "Never reproduce the sheet, a grid, a collage, side-by-side panels or a split image.",
  ] : [
    "Edit the input photo. The person in this photo is the subject of a new image.",
  ];
  const identity = referenceKind === "wardrobe" ? [
    "This person always wears a mask that covers the face. Keep the same mask, outfit style, body build and",
    "visible skin tone as in the reference. Never remove the mask, never show, invent or reveal a face.",
  ] : [
    "Keep this exact person recognisable: same face shape, eyes, nose, mouth, skin tone, facial hair, hairline",
    "and hairstyle, with natural facial proportions. Do not change age or ethnicity. Do not beautify, cartoonise",
    "or swap the face.",
  ];
  return [
    ...source,
    ...identity,
    ...(traitText ? [`Confirmed traits of this person (keep them): ${traitText}`] : []),
    `Scene to create with this person: ${text}`,
    "Photorealistic, natural skin texture. Exactly one image, no text, no watermark, no logos.",
  ].join("\n");
}

module.exports = {
  PERSONA_ID_PATTERN,
  STATUSES,
  AUDIENCES,
  ROLES,
  REFERENCE_KINDS,
  REFERENCE_SLOTS,
  TRAITS_MAX_CHARS,
  REFERENCE_MAX_BYTES,
  PREVIEW_MAX_BYTES,
  STORAGE_ROOT,
  COLLECTION,
  PersonaInputError,
  slugify,
  personaIdFor,
  parseManageRequest,
  decodeImage,
  referenceSlots,
  approvalBlocker,
  canView,
  isSelectable,
  presentOwnerPersona,
  personaScene,
  composePersonaEditPrompt,
};
