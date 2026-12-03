"use strict";

// Stil-Profil pro Nutzer unter users/{uid}/songwriting/styleProfile. Kein Client-Zugriff: firestore.rules hat
// für diesen Unterpfad keine Freigabe (Standard: verweigert); nur dieser Server liest und schreibt.
const COLLECTION = "songwriting";
const DOCUMENT = "styleProfile";
const MAX_CHARS = 4000;

function createCoWriterProfileStore({db, serverTimestamp}) {
  const ref = uid => db.collection("users").doc(uid).collection(COLLECTION).doc(DOCUMENT);
  const present = snapshot => {
    const data = snapshot.exists ? snapshot.data() : null;
    if (typeof data?.text !== "string" || !data.text.trim()) return null;
    const updatedAt = data.updatedAt?.toDate?.();
    return {text: data.text, updatedAt: updatedAt ? updatedAt.toISOString() : null};
  };
  return {
    async read(uid) {
      return present(await ref(uid).get());
    },
    async write(uid, text) {
      const trimmed = String(text || "").trim().slice(0, MAX_CHARS);
      if (!trimmed) return null;
      await ref(uid).set({text: trimmed, updatedAt: serverTimestamp(), version: 1});
      return {text: trimmed, updatedAt: new Date().toISOString()};
    },
    async clear(uid) {
      await ref(uid).delete();
    },
  };
}

module.exports = {createCoWriterProfileStore};
