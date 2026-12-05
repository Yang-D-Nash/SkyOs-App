"use strict";

// Speicher der Personen-Auswahl. Kein Client-Zugriff:
//   Firestore aiPersonaReferences/{personaId}   (firestore.rules: verweigert)
//   Storage   private/aiPersonaReferences/...   (storage.rules: verweigert)
// Bilder werden ohne Download-Token gespeichert, es gibt also keine öffentliche URL. Gelesen wird nur
// über das Admin-SDK in den Functions.
const {COLLECTION, STORAGE_ROOT, PersonaInputError} = require("./persona-policy");

function createPersonaStore({db, bucket, now = () => Date.now()}) {
  const collection = db.collection(COLLECTION);

  async function list() {
    const snapshot = await collection.limit(500).get();
    return snapshot.docs.map(doc => ({id: doc.id, data: doc.data()}));
  }

  async function get(personaId) {
    const snapshot = await collection.doc(personaId).get();
    return snapshot.exists ? snapshot.data() : null;
  }

  async function findByArtistId(artistId) {
    const snapshot = await collection.where("artistId", "==", artistId).limit(2).get();
    return snapshot.docs.map(doc => doc.id);
  }

  /** Legt nur an, wenn es die ID noch nicht gibt. Gibt false zurück, wenn sie schon existiert. */
  async function createIfMissing(personaId, data, actorUid) {
    return db.runTransaction(async transaction => {
      const ref = collection.doc(personaId);
      const snapshot = await transaction.get(ref);
      if (snapshot.exists) return false;
      const at = now();
      transaction.set(ref, {...data, revision: 1, archived: false, createdAtMs: at, updatedAtMs: at,
        createdBy: actorUid, updatedBy: actorUid});
      return true;
    });
  }

  /** Änderung nur auf dem Stand, den der Owner gesehen hat (Schutz vor gleichzeitigen Änderungen). */
  async function update(personaId, expectedRevision, mutate, actorUid) {
    return db.runTransaction(async transaction => {
      const ref = collection.doc(personaId);
      const snapshot = await transaction.get(ref);
      if (!snapshot.exists) throw new PersonaInputError("persona_not_found", "Diese Person gibt es nicht mehr.", "not-found");
      const current = snapshot.data();
      const revision = Number(current.revision) || 0;
      if (revision !== expectedRevision) {
        throw new PersonaInputError("persona_conflict",
            "Diese Person wurde inzwischen geändert. Bitte neu laden.", "aborted");
      }
      const patch = mutate(current);
      const next = {...current, ...patch, revision: revision + 1, updatedAtMs: now(), updatedBy: actorUid};
      transaction.set(ref, next);
      return next;
    });
  }

  const filePath = (personaId, kind, sha256, mimeType) =>
    `${STORAGE_ROOT}/${personaId}/${kind}-${sha256.slice(0, 16)}.${mimeType === "image/png" ? "png" : "jpg"}`;

  async function saveImage(personaId, kind, image) {
    const path = filePath(personaId, kind, image.sha256, image.mimeType);
    await bucket.file(path).save(image.buffer, {
      resumable: false,
      contentType: image.mimeType,
      metadata: {cacheControl: "private, no-store", metadata: {personaId, kind, sha256: image.sha256}},
    });
    return {path, sha256: image.sha256, mimeType: image.mimeType, bytes: image.buffer.length};
  }

  async function readImage(path) {
    if (typeof path !== "string" || !path.startsWith(`${STORAGE_ROOT}/`)) return null;
    try {
      const [buffer] = await bucket.file(path).download();
      return buffer;
    } catch (error) {
      if (error?.code === 404) return null;
      throw error;
    }
  }

  async function deleteImages(paths) {
    await Promise.all(paths.filter(path => typeof path === "string" && path.startsWith(`${STORAGE_ROOT}/`))
        .map(path => bucket.file(path).delete({ignoreNotFound: true}).catch(() => {})));
  }

  return {list, get, findByArtistId, createIfMissing, update, saveImage, readImage, deleteImages};
}

module.exports = {createPersonaStore};
