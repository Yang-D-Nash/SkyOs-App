"use strict";

// Callable-Logik des KI-Arbeitsbereichs (manageAiWorkspace) und Kontext für generateAiText.
// functions/index.js prüft nur Sicherheit und Zugang und verdrahtet hierher.
const {
  WorkspaceInputError,
  workspaceLimitsFor,
  normalizeId,
  normalizeSessionId,
  normalizeProjectInput,
  normalizeAssistantInput,
  composeWorkspaceContext,
  ICONS,
} = require("./workspace");

const ACTIONS = Object.freeze(["list", "saveProject", "deleteProject", "saveAssistant", "deleteAssistant", "assignSession"]);

// Optionales Feld für assignSession: fehlt → unverändert, null/"" → entfernen, sonst Kennung.
function optionalAssignment(data, field) {
  if (!Object.prototype.hasOwnProperty.call(data, field)) return undefined;
  return normalizeId(data[field]);
}

async function handleAiWorkspaceRequest({uid, plan, data = {}, store}) {
  const action = typeof data.action === "string" ? data.action : "";
  if (!ACTIONS.includes(action)) throw new WorkspaceInputError("Unbekannte Aktion.");
  const limits = workspaceLimitsFor(plan);
  switch (action) {
    case "list": {
      const listed = await store.list(uid);
      return {...listed, limits: {projects: limits.projects, assistants: limits.assistants, unlimited: limits.unlimited},
        icons: ICONS};
    }
    case "saveProject":
      return {project: await store.save(uid, "project", normalizeProjectInput(data.project || {}), limits.projects)};
    case "saveAssistant":
      return {assistant: await store.save(uid, "assistant", normalizeAssistantInput(data.assistant || {}), limits.assistants)};
    case "deleteProject":
      await store.remove(uid, "project", normalizeId(data.id, {required: true}));
      return {deleted: true};
    case "deleteAssistant":
      await store.remove(uid, "assistant", normalizeId(data.id, {required: true}));
      return {deleted: true};
    case "assignSession": {
      const sessionId = normalizeSessionId(data.sessionId);
      const projectId = optionalAssignment(data, "projectId");
      const assistantId = optionalAssignment(data, "assistantId");
      // Nur eigene, existierende Einträge zuordnen.
      const [project, assistant] = await Promise.all([
        projectId ? store.get(uid, "project", projectId) : null,
        assistantId ? store.get(uid, "assistant", assistantId) : null]);
      if ((projectId && !project) || (assistantId && !assistant)) {
        throw new WorkspaceInputError("Dieses Projekt oder dieser Assistent existiert nicht mehr.", "not-found");
      }
      return {assignment: await store.assign(uid, sessionId, {projectId, assistantId})};
    }
    default:
      throw new WorkspaceInputError("Unbekannte Aktion.");
  }
}

// Für generateAiText: Anweisungen von Projekt/Assistent laden (nur aus dem eigenen Konto) und die Zuordnung des
// Chats festhalten. Fehlende oder gelöschte Einträge werden still ignoriert – der Chat funktioniert weiter.
async function resolveAiWorkspaceContext({uid, sessionId, projectId, assistantId, store, logger = null}) {
  if (!uid || (!projectId && !assistantId)) return {context: "", record: () => Promise.resolve()};
  const [project, assistant] = await Promise.all([
    projectId ? store.get(uid, "project", projectId).catch(() => null) : null,
    assistantId ? store.get(uid, "assistant", assistantId).catch(() => null) : null]);
  const context = composeWorkspaceContext({project, assistant});
  const record = () => {
    if (!sessionId || (!project && !assistant)) return Promise.resolve();
    let normalized;
    try {
      normalized = normalizeSessionId(sessionId);
    } catch (_) {
      return Promise.resolve();
    }
    return store.assign(uid, normalized, {projectId: project ? project.id : undefined,
      assistantId: assistant ? assistant.id : undefined}).catch(error => {
      logger?.warn?.("AI workspace assignment failed.", {reason: error instanceof Error ? error.message : "unknown"});
    });
  };
  return {context, record};
}

module.exports = {ACTIONS, handleAiWorkspaceRequest, resolveAiWorkspaceContext};
