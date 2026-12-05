"use strict";

// Regeln der Personen-Auswahl für die Bild-KI (reine Logik, kein Firebase- oder Anbieter-Zugriff).
//
// Drei Dinge bleiben getrennt:
//   - App-Profil:     artistId (Artist-Seite im Katalog, optional)
//   - Projektcredit:  role + creditNote (nur Beschreibung, keine Freigabe)
//   - Bildfreigabe:   status "approved" + hinterlegte Gesichtsreferenz
// Credits, Links oder Bildkandidaten allein geben nie frei. Nur der Owner setzt "approved".
const crypto = require("node:crypto");
const {z} = require("zod");

const PERSONA_ID_PATTERN = /^(artist|person)-[A-Za-z0-9][A-Za-z0-9_-]{1,72}$/;
const ARTIST_ID_PATTERN = /^[A-Za-z0-9][A-Za-z0-9_-]{0,71}$/;
const STATUSES = Object.freeze(["draft", "approved", "blocked"]);
const AUDIENCES = Object.freeze(["owner", "team", "everyone"]);
const ROLES = Object.freeze(["artist", "producer", "crew", "other"]);
const REFERENCE_KINDS = Object.freeze(["face", "wardrobe"]);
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
  }),
  z.object({
    action: z.literal("uploadReference"),
    personaId: personaIdSchema,
    expectedRevision: revisionSchema,
    referenceBase64: z.string().min(16).max(Math.ceil(REFERENCE_MAX_BYTES * 4 / 3) + 8),
    previewBase64: z.string().min(16).max(Math.ceil(PREVIEW_MAX_BYTES * 4 / 3) + 8),
  }),
  z.object({action: z.literal("clearReference"), personaId: personaIdSchema, expectedRevision: revisionSchema}),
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

/** Freigabe nur mit vorhandener Gesichtsreferenz. Outfit-Aufnahmen (z. B. maskiert) sind kein Gesichtsfoto. */
function approvalBlocker(persona) {
  if (persona.archived === true) return "persona_archived";
  if (persona.referenceKind !== "face") return "persona_reference_not_face";
  if (!persona.reference?.path || !persona.reference?.sha256 || !persona.preview?.path) return "persona_reference_missing";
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
    hasReference: Boolean(data.reference?.path),
    referenceSha256: data.reference?.sha256 || null,
    approvalBlocker: approvalBlocker(data),
    updatedAtMs: Number(data.updatedAtMs) || 0,
  };
}

/**
 * Auftrag an das Bearbeitungsmodell. Die Person kommt aus dem Referenzbild, die Szene vom Nutzer.
 * Englisch, weil die Bildmodelle Anweisungen auf Englisch am zuverlässigsten befolgen; die Szene bleibt
 * in der Sprache des Nutzers.
 */
function composePersonaEditPrompt(scene) {
  const text = String(scene || "").trim().slice(0, SCENE_MAX_CHARS);
  if (!text) throw new PersonaInputError("persona_scene_missing", "Bitte die Szene beschreiben.");
  return [
    "Edit the input photo. The person in this photo is the subject of a new image.",
    "Keep this exact person recognisable: same face shape, eyes, nose, mouth, skin tone, facial hair, hairline",
    "and hairstyle, with natural facial proportions. Do not change age or ethnicity. Do not beautify, cartoonise",
    "or swap the face.",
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
  REFERENCE_MAX_BYTES,
  PREVIEW_MAX_BYTES,
  STORAGE_ROOT,
  COLLECTION,
  PersonaInputError,
  slugify,
  personaIdFor,
  parseManageRequest,
  decodeImage,
  approvalBlocker,
  canView,
  isSelectable,
  presentOwnerPersona,
  composePersonaEditPrompt,
};
