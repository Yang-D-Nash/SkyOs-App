"use strict";

// Speicher des KI-Arbeitsbereichs. Kein Client-Zugriff: firestore.rules gibt diese Pfade nicht frei
// (Standard: verweigert); nur der Server liest und schreibt.
//   users/{uid}/aiProjects/{id}      Projekte
//   users/{uid}/aiAssistants/{id}    eigene Assistenten
//   users/{uid}/aiWorkspace/assignments  {sessions: {<chatId>: {projectId, assistantId, updatedAt}}}
const crypto = require("node:crypto");
const {
  WorkspaceInputError,
  canCreate,
  limitReachedMessage,
  prunedAssignments,
  presentProject,
  presentAssistant,
} = require("./workspace");

const COLLECTIONS = Object.freeze({project: "aiProjects", assistant: "aiAssistants"});

function createAiWorkspaceStore({db, serverTimestamp, now = () => Date.now()}) {
  const userRef = uid => db.collection("users").doc(uid);
  const collection = (uid, kind) => userRef(uid).collection(COLLECTIONS[kind]);
  const assignmentsRef = uid => userRef(uid).collection("aiWorkspace").doc("assignments");
  const present = kind => kind === "assistant" ? presentAssistant : presentProject;

  async function listKind(uid, kind) {
    const snapshot = await collection(uid, kind).orderBy("updatedAtMs", "desc").limit(500).get();
    return snapshot.docs.map(doc => present(kind)(doc.id, doc.data()));
  }

  async function readAssignments(uid) {
    const snapshot = await assignmentsRef(uid).get();
    const sessions = snapshot.exists ? snapshot.data()?.sessions : null;
    return sessions && typeof sessions === "object" ? sessions : {};
  }

  return {
    async list(uid) {
      const [projects, assistants, assignments] = await Promise.all([
        listKind(uid, "project"), listKind(uid, "assistant"), readAssignments(uid)]);
      return {projects, assistants, assignments};
    },

    async get(uid, kind, id) {
      if (!id) return null;
      const snapshot = await collection(uid, kind).doc(id).get();
      return snapshot.exists ? present(kind)(snapshot.id, snapshot.data()) : null;
    },

    // Anlegen zählt in derselben Transaktion, damit parallele Anfragen die Tarifgrenze nicht überschreiten.
    async save(uid, kind, input, limit) {
      const fields = kind === "assistant" ?
        {name: input.name, instructions: input.instructions, icon: input.icon, starters: input.starters} :
        {name: input.name, instructions: input.instructions, icon: input.icon};
      return db.runTransaction(async transaction => {
        if (input.id) {
          const ref = collection(uid, kind).doc(input.id);
          const existing = await transaction.get(ref);
          if (!existing.exists) throw new WorkspaceInputError("Dieser Eintrag existiert nicht mehr.", "not-found");
          const updatedAtMs = now();
          transaction.set(ref, {...fields, updatedAt: serverTimestamp(), updatedAtMs}, {merge: true});
          return present(kind)(input.id, {...fields, updatedAtMs});
        }
        const countSnapshot = limit === null ? null :
          await transaction.get(collection(uid, kind).select().limit(limit + 1));
        if (countSnapshot && !canCreate(limit, countSnapshot.size)) {
          throw new WorkspaceInputError(limitReachedMessage(kind, limit), "resource-exhausted");
        }
        const id = crypto.randomUUID().replace(/-/g, "").slice(0, 20);
        const updatedAtMs = now();
        transaction.set(collection(uid, kind).doc(id),
          {...fields, createdAt: serverTimestamp(), updatedAt: serverTimestamp(), updatedAtMs});
        return present(kind)(id, {...fields, updatedAtMs});
      });
    },

    // Löschen entfernt den Eintrag und seine Zuordnungen; die Chats selbst bleiben erhalten.
    async remove(uid, kind, id) {
      const field = kind === "assistant" ? "assistantId" : "projectId";
      await db.runTransaction(async transaction => {
        const ref = assignmentsRef(uid);
        const snapshot = await transaction.get(ref);
        const sessions = snapshot.exists && snapshot.data()?.sessions ? {...snapshot.data().sessions} : {};
        let changed = false;
        for (const [sessionId, value] of Object.entries(sessions)) {
          if (value?.[field] !== id) continue;
          const next = {...value, [field]: null};
          if (!next.projectId && !next.assistantId) delete sessions[sessionId];
          else sessions[sessionId] = next;
          changed = true;
        }
        if (changed) transaction.set(ref, {sessions, updatedAt: serverTimestamp()});
        transaction.delete(collection(uid, kind).doc(id));
      });
    },

    // projectId/assistantId: Kennung, null (entfernen) oder undefined (unverändert).
    async assign(uid, sessionId, {projectId, assistantId}) {
      return db.runTransaction(async transaction => {
        const ref = assignmentsRef(uid);
        const snapshot = await transaction.get(ref);
        const sessions = snapshot.exists && snapshot.data()?.sessions ? {...snapshot.data().sessions} : {};
        const previous = sessions[sessionId] || {};
        const next = {
          projectId: projectId === undefined ? (previous.projectId || null) : projectId,
          assistantId: assistantId === undefined ? (previous.assistantId || null) : assistantId,
          updatedAt: now(),
        };
        if (!next.projectId && !next.assistantId) delete sessions[sessionId];
        else sessions[sessionId] = next;
        transaction.set(ref, {sessions: prunedAssignments(sessions), updatedAt: serverTimestamp()});
        return sessions[sessionId] || null;
      });
    },
  };
}

module.exports = {createAiWorkspaceStore};
