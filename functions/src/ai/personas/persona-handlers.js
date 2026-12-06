"use strict";

// Abläufe der Personen-Auswahl: Owner-Verwaltung, Liste für die App und Auflösung für generateAiVisual.
// Der Speicher wird hereingereicht (persona-store.js); hier gibt es keinen direkten Firebase-Zugriff.
const crypto = require("node:crypto");
const {
  REFERENCE_MAX_BYTES,
  PREVIEW_MAX_BYTES,
  REFERENCE_SLOTS,
  PersonaInputError,
  personaIdFor,
  parseManageRequest,
  decodeImage,
  referenceSlots,
  approvalBlocker,
  canView,
  isSelectable,
  presentOwnerPersona,
} = require("./persona-policy");
const {PERSONA_SEED} = require("./persona-seed");

const sortByName = (a, b) => a.displayName.localeCompare(b.displayName, "de", {sensitivity: "base"});

async function previewBase64(store, data) {
  const buffer = data.preview?.path ? await store.readImage(data.preview.path) : null;
  return buffer ? {previewBase64: buffer.toString("base64"), previewMimeType: data.preview.mimeType || "image/jpeg"} :
    {previewBase64: null, previewMimeType: null};
}

async function ownerList(store) {
  const rows = await store.list();
  const personas = await Promise.all(rows.map(async ({id, data}) => ({
    ...presentOwnerPersona(id, data), ...await previewBase64(store, data)})));
  return {personas: personas.sort(sortByName)};
}

async function assertArtistUnlinked(store, artistId, personaId) {
  if (!artistId) return;
  const linked = (await store.findByArtistId(artistId)).filter(id => id !== personaId);
  if (linked.length) {
    throw new PersonaInputError("persona_artist_taken",
        "Dieses Artist-Profil ist schon einer anderen Person zugeordnet.", "already-exists");
  }
}

async function upsert(store, input, uid) {
  const fields = {displayName: input.displayName, aliases: input.aliases, artistId: input.artistId || null,
    role: input.role, creditNote: input.creditNote, referenceKind: input.referenceKind, audience: input.audience,
    ownerNote: input.ownerNote, ...(typeof input.traits === "string" ? {traits: input.traits} : {})};
  if (!input.personaId) {
    const personaId = personaIdFor(fields);
    await assertArtistUnlinked(store, fields.artistId, personaId);
    const created = await store.createIfMissing(personaId, {...fields, status: "draft"}, uid);
    if (!created) {
      throw new PersonaInputError("persona_exists", "Diese Person gibt es schon. Bitte den Eintrag bearbeiten.",
          "already-exists");
    }
    return {personaId};
  }
  if (typeof input.expectedRevision !== "number") {
    throw new PersonaInputError("persona_request_invalid", "Die Eingabe ist unvollständig oder ungültig.");
  }
  await assertArtistUnlinked(store, fields.artistId, input.personaId);
  await store.update(input.personaId, input.expectedRevision, current => {
    const next = {...current, ...fields};
    // Eine Änderung, die die Freigabe ungültig macht (z. B. nur noch Outfit), nimmt die Freigabe zurück.
    return current.status === "approved" && approvalBlocker(next) ? {...fields, status: "draft"} : fields;
  }, uid);
  return {personaId: input.personaId};
}

const imagePaths = data => [...Object.values(referenceSlots(data)).map(ref => ref.path), data?.reference?.path,
  data?.preview?.path].filter(Boolean);

/**
 * Ein Foto für einen Winkel. Frontal bringt das Vorschaubild mit. Jedes neue Foto setzt die Freigabe zurück,
 * weil die Freigabe für genau diese Fotos gilt. Ältere Einträge (nur `reference`) werden dabei übernommen.
 */
async function uploadReference(store, input, uid) {
  const slot = input.slot || "front";
  const reference = decodeImage(input.referenceBase64, REFERENCE_MAX_BYTES);
  const preview = slot === "front" ? decodeImage(input.previewBase64, PREVIEW_MAX_BYTES) : null;
  const saved = {reference: await store.saveImage(input.personaId, `reference-${slot}`, reference),
    preview: preview ? await store.saveImage(input.personaId, "preview", preview) : null};
  const savedPaths = [saved.reference.path, saved.preview?.path].filter(Boolean);
  let previous = null;
  let next = null;
  try {
    next = await store.update(input.personaId, input.expectedRevision, current => {
      if (current.archived === true) throw new PersonaInputError("persona_archived", "Diese Person ist archiviert.");
      previous = current;
      return {references: {...referenceSlots(current), [slot]: saved.reference}, reference: null,
        ...(saved.preview ? {preview: saved.preview} : {}),
        status: current.status === "blocked" ? "blocked" : "draft"};
    }, uid);
  } catch (error) {
    const kept = new Set(imagePaths(previous));
    await store.deleteImages(savedPaths.filter(path => !kept.has(path)));
    throw error;
  }
  const kept = new Set(imagePaths(next));
  await store.deleteImages(imagePaths(previous).filter(path => !kept.has(path)));
  return {personaId: input.personaId};
}

/** Ein Winkel oder (ohne slot) alle Fotos. Ohne Frontalfoto fehlt auch das Vorschaubild. */
async function clearReference(store, input, uid) {
  let previous = null;
  const next = await store.update(input.personaId, input.expectedRevision, current => {
    previous = current;
    const remaining = {...referenceSlots(current)};
    if (input.slot) delete remaining[input.slot]; else REFERENCE_SLOTS.forEach(slot => delete remaining[slot]);
    return {references: remaining, reference: null, ...(remaining.front ? {} : {preview: null}),
      status: current.status === "blocked" ? "blocked" : "draft"};
  }, uid);
  const kept = new Set(imagePaths(next));
  await store.deleteImages(imagePaths(previous).filter(path => !kept.has(path)));
  return {personaId: input.personaId};
}

async function setStatus(store, input, uid) {
  await store.update(input.personaId, input.expectedRevision, current => {
    if (input.status === "approved") {
      const blocker = approvalBlocker(current);
      if (blocker) {
        throw new PersonaInputError(blocker, blocker === "persona_reference_not_face" ?
          "Diese Bildart kann nicht freigegeben werden." : "Für die Freigabe fehlt das Referenzbild.",
        "failed-precondition");
      }
      return {status: "approved", approvedAtMs: Date.now(), approvedBy: uid};
    }
    return {status: input.status};
  }, uid);
  return {personaId: input.personaId};
}

async function seedDrafts(store, uid) {
  let created = 0;
  for (const entry of PERSONA_SEED) {
    const fields = {displayName: entry.displayName, aliases: entry.aliases, artistId: null, role: entry.role,
      creditNote: entry.creditNote, referenceKind: entry.referenceKind || "face", audience: "owner",
      ownerNote: entry.ownerNote || "", traits: "", status: "draft"};
    if (await store.createIfMissing(personaIdFor(fields), fields, uid)) created += 1;
  }
  return {created};
}

/** Owner-Verwaltung. Der Aufrufer hat den Owner bereits geprüft. */
async function manageAiPersonas({store, data, uid}) {
  const input = parseManageRequest(data);
  switch (input.action) {
    case "list": return ownerList(store);
    case "seedDrafts": return {...await seedDrafts(store, uid), ...await ownerList(store)};
    case "upsert": return {...await upsert(store, input, uid), ...await ownerList(store)};
    case "uploadReference": return {...await uploadReference(store, input, uid), ...await ownerList(store)};
    case "clearReference": return {...await clearReference(store, input, uid), ...await ownerList(store)};
    case "setStatus": return {...await setStatus(store, input, uid), ...await ownerList(store)};
    case "archive":
      await store.update(input.personaId, input.expectedRevision, () => ({archived: true, status: "blocked"}), uid);
      return {personaId: input.personaId, ...await ownerList(store)};
    default:
      throw new PersonaInputError("persona_request_invalid", "Unbekannte Aktion.");
  }
}

/** Auswählbare Personen für die Bild-KI: nur Name, Namensvarianten und das freigegebene Vorschaubild. */
async function listSelectablePersonas({store, viewer}) {
  const rows = (await store.list()).filter(({data}) => isSelectable(data, viewer));
  const personas = await Promise.all(rows.map(async ({id, data}) => {
    const preview = await previewBase64(store, data);
    if (!preview.previewBase64) return null;
    return {personaId: id, displayName: data.displayName, aliases: Array.isArray(data.aliases) ? data.aliases : [],
      ...preview};
  }));
  return {personas: personas.filter(Boolean).sort(sortByName)};
}

async function readVerified(store, ref) {
  const buffer = await store.readImage(ref.path);
  if (!buffer) return null;
  return crypto.createHash("sha256").update(buffer).digest("hex") === ref.sha256 ? buffer : null;
}

/**
 * Löst eine Personen-ID in die freigegebenen Fotos auf. Unsichtbare und archivierte Personen melden sich wie
 * fehlende (keine Auskunft, ob es sie gibt). Jede Datei wird gegen die gespeicherte Prüfsumme geprüft.
 * Frontal ist Pflicht; ein fehlerhafter Zusatzwinkel fällt weg. Mehrere Fotos werden zu einem Referenzblatt.
 */
async function resolvePersonaReference({store, personaId, viewer, composeSheet}) {
  const data = await store.get(personaId);
  if (!data || data.archived === true || !canView(data, viewer)) {
    throw new PersonaInputError("persona_not_found", "Diese Person ist für Bilder nicht verfügbar.", "not-found");
  }
  if (data.status !== "approved") {
    throw new PersonaInputError("persona_blocked", "Diese Person ist für Bilder gerade gesperrt.", "permission-denied");
  }
  const missing = () => new PersonaInputError("persona_reference_missing",
      "Für diese Person ist gerade kein freigegebenes Referenzbild hinterlegt.", "failed-precondition");
  if (approvalBlocker(data)) throw missing();
  const slots = referenceSlots(data);
  const front = await readVerified(store, slots.front);
  if (!front) throw missing();
  const extras = await Promise.all(REFERENCE_SLOTS.filter(slot => slot !== "front" && slots[slot])
      .map(slot => readVerified(store, slots[slot])));
  const photos = [front, ...extras.filter(Boolean)];
  const image = photos.length > 1 && composeSheet ? await composeSheet(photos) :
    {buffer: front, mimeType: slots.front.mimeType || "image/jpeg"};
  return {
    persona: {personaId, displayName: data.displayName},
    imageDataUrl: `data:${image.mimeType};base64,${image.buffer.toString("base64")}`,
    photoCount: photos.length > 1 && composeSheet ? photos.length : 1,
    traits: typeof data.traits === "string" ? data.traits : "",
    referenceKind: data.referenceKind === "wardrobe" ? "wardrobe" : "face",
  };
}

module.exports = {manageAiPersonas, listSelectablePersonas, resolvePersonaReference};
