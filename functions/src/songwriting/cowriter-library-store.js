"use strict";

// Speicher der Co-Writer-Bibliothek unter users/{uid}/songwritingLibrary/{entryId}. Kein Client-Zugriff:
// firestore.rules gibt den Pfad nicht frei (Standard: verweigert); nur der Server liest und schreibt.
const crypto = require("node:crypto");
const {LibraryInputError, libraryFullMessage, presentLibraryEntry} = require("./cowriter-library");

const COLLECTION = "songwritingLibrary";
const LIST_MAX = 1000;

function createCoWriterLibraryStore({db, serverTimestamp, now = () => Date.now()}) {
  const collection = uid => db.collection("users").doc(uid).collection(COLLECTION);

  return {
    // Für die Auswahl pro Anfrage reichen die jüngsten Einträge (begrenzt Lesezugriffe).
    async list(uid, {limit = LIST_MAX} = {}) {
      const snapshot = await collection(uid).orderBy("updatedAtMs", "desc").limit(Math.min(limit, LIST_MAX)).get();
      return snapshot.docs.map(doc => presentLibraryEntry(doc.id, doc.data()));
    },

    // Anlegen zählt in derselben Transaktion, damit parallele Anfragen die Tarifgrenze nicht überschreiten.
    async save(uid, entry, limit) {
      const fields = {type: entry.type, title: entry.title, text: entry.text, tags: entry.tags};
      return db.runTransaction(async transaction => {
        const updatedAtMs = now();
        if (entry.id) {
          const ref = collection(uid).doc(entry.id);
          const existing = await transaction.get(ref);
          if (!existing.exists) throw new LibraryInputError("Dieser Eintrag existiert nicht mehr.", "not-found");
          transaction.set(ref, {...fields, updatedAt: serverTimestamp(), updatedAtMs}, {merge: true});
          return presentLibraryEntry(entry.id, {...fields, updatedAtMs});
        }
        if (limit !== null) {
          const count = await transaction.get(collection(uid).select().limit(limit + 1));
          if (count.size >= limit) throw new LibraryInputError(libraryFullMessage(limit), "resource-exhausted");
        }
        const id = crypto.randomUUID().replace(/-/g, "").slice(0, 20);
        transaction.set(collection(uid).doc(id), {...fields, createdAt: serverTimestamp(), updatedAt: serverTimestamp(), updatedAtMs});
        return presentLibraryEntry(id, {...fields, updatedAtMs});
      });
    },

    async remove(uid, id) {
      await collection(uid).doc(id).delete();
    },

    // „Alles löschen“: seitenweise, bis nichts mehr übrig ist.
    async clear(uid) {
      for (let page = 0; page < 20; page += 1) {
        const snapshot = await collection(uid).limit(400).get();
        if (snapshot.empty) return;
        const batch = db.batch();
        snapshot.docs.forEach(doc => batch.delete(doc.ref));
        await batch.commit();
      }
    },
  };
}

module.exports = {createCoWriterLibraryStore};
