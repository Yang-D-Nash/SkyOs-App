"use strict";

// KI-Arbeitsbereich (Owner 04.12.2026): Seitenleiste wie bei ChatGPT/Claude/Gemini mit Projekten (Ordner mit
// gemeinsamen Anweisungen) und eigenen Assistenten (Name, Symbol, Anweisungen, Startfragen).
// Reine Regeln – kein SDK, kein Netzwerk. Grenzen je Tarif schützen Speicher und Übersicht, nicht das Gateway:
// Chatten bleibt frei (src/ai/credits.js). Nichts wird bei einem Tarifwechsel gelöscht; nur Neuanlegen stoppt.

const {isCreditUnlimitedPlan, OWNER_UNLIMITED_PLAN} = require("./credits");

const WORKSPACE_LIMITS = Object.freeze({
  free: Object.freeze({projects: 3, assistants: 1}),
  creator: Object.freeze({projects: 10, assistants: 5}),
  studio: Object.freeze({projects: 50, assistants: 20}),
});

const NAME_MAX = 60;
const INSTRUCTIONS_MAX = 4000;
const STARTER_MAX = 120;
const STARTERS_MAX = 4;
const ASSIGNMENTS_MAX = 400;
// Obergrenze des Kontextblocks im Prompt (Projekt + Assistent), damit Verlauf und Frage Platz behalten.
const CONTEXT_MAX = 6000;

const ID_PATTERN = /^[A-Za-z0-9_-]{6,64}$/;
const SESSION_ID_PATTERN = /^[0-9A-Fa-f-]{36}$/;
const ICONS = Object.freeze(["sparkles", "folder", "music", "mic", "pen", "lightbulb", "megaphone", "calendar",
  "chart", "heart", "star", "camera", "book", "rocket", "flame", "globe"]);
const DEFAULT_PROJECT_ICON = "folder";
const DEFAULT_ASSISTANT_ICON = "sparkles";

class WorkspaceInputError extends Error {
  constructor(message, code = "invalid-argument") {
    super(message);
    this.name = "WorkspaceInputError";
    this.code = code;
  }
}

// Tarif für die Grenzen: Owner und Crew (admin → internal_team) unbegrenzt, sonst Abo-Tarif, sonst Gratis.
function workspacePlanKey({isOwner = false, quotaPlan = "", entitlementPlan = ""} = {}) {
  if (isOwner || quotaPlan === OWNER_UNLIMITED_PLAN || entitlementPlan === OWNER_UNLIMITED_PLAN) return OWNER_UNLIMITED_PLAN;
  if (isCreditUnlimitedPlan(quotaPlan)) return quotaPlan;
  if (WORKSPACE_LIMITS[entitlementPlan]) return entitlementPlan;
  if (WORKSPACE_LIMITS[quotaPlan]) return quotaPlan;
  return "free";
}

// null = unbegrenzt.
function workspaceLimitsFor(plan) {
  if (isCreditUnlimitedPlan(plan)) return {projects: null, assistants: null, unlimited: true};
  const base = WORKSPACE_LIMITS[plan] || WORKSPACE_LIMITS.free;
  return {projects: base.projects, assistants: base.assistants, unlimited: false};
}

function canCreate(limit, currentCount) {
  return limit === null || currentCount < limit;
}

function limitReachedMessage(kind, limit) {
  const noun = kind === "assistant" ?
    (limit === 1 ? "einen eigenen Assistenten" : `${limit} eigene Assistenten`) :
    (limit === 1 ? "ein Projekt" : `${limit} Projekte`);
  return `In deinem Tarif sind ${noun} möglich. Lösche einen Eintrag oder wechsle den Tarif, um mehr anzulegen.`;
}

function cleanText(value, max) {
  if (value === null || value === undefined) return "";
  if (typeof value !== "string") throw new WorkspaceInputError("Ungültiger Text.");
  // Steuerzeichen außer Zeilenumbruch und Tab entfernen.
  // eslint-disable-next-line no-control-regex
  return value.replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/g, "").trim().slice(0, max);
}

function normalizeId(value, {required = false} = {}) {
  if (value === null || value === undefined || value === "") {
    if (required) throw new WorkspaceInputError("Der Eintrag fehlt.");
    return null;
  }
  if (typeof value !== "string" || !ID_PATTERN.test(value)) throw new WorkspaceInputError("Ungültige Kennung.");
  return value;
}

function normalizeSessionId(value) {
  if (typeof value !== "string" || !SESSION_ID_PATTERN.test(value)) throw new WorkspaceInputError("Ungültiger Chat.");
  return value.toUpperCase();
}

function normalizeIcon(value, fallback) {
  return typeof value === "string" && ICONS.includes(value) ? value : fallback;
}

function normalizeProjectInput(data = {}) {
  const name = cleanText(data.name, NAME_MAX);
  if (!name) throw new WorkspaceInputError("Gib dem Projekt einen Namen.");
  return {
    id: normalizeId(data.id),
    name,
    instructions: cleanText(data.instructions, INSTRUCTIONS_MAX),
    icon: normalizeIcon(data.icon, DEFAULT_PROJECT_ICON),
  };
}

function normalizeAssistantInput(data = {}) {
  const name = cleanText(data.name, NAME_MAX);
  if (!name) throw new WorkspaceInputError("Gib dem Assistenten einen Namen.");
  const instructions = cleanText(data.instructions, INSTRUCTIONS_MAX);
  if (!instructions) throw new WorkspaceInputError("Schreib dem Assistenten kurz, was er tun soll.");
  const rawStarters = Array.isArray(data.starters) ? data.starters : [];
  const starters = rawStarters
    .filter(item => typeof item === "string")
    .map(item => cleanText(item, STARTER_MAX))
    .filter(Boolean)
    .slice(0, STARTERS_MAX);
  return {
    id: normalizeId(data.id),
    name,
    instructions,
    icon: normalizeIcon(data.icon, DEFAULT_ASSISTANT_ICON),
    starters,
  };
}

// Zuordnung Chat → Projekt/Assistent; die ältesten Einträge fallen über der Obergrenze weg.
function prunedAssignments(assignments = {}, max = ASSIGNMENTS_MAX) {
  const entries = Object.entries(assignments || {}).filter(([, value]) => value && typeof value === "object");
  if (entries.length <= max) return Object.fromEntries(entries);
  entries.sort((a, b) => Number(b[1].updatedAt || 0) - Number(a[1].updatedAt || 0));
  return Object.fromEntries(entries.slice(0, max));
}

// Anweisungen werden als begrenzter Block vor die Nutzeranfrage gestellt. Sie bleiben Nutzerinhalt:
// Sicherheits- und Plattformregeln des Bots stehen davor und haben Vorrang.
function composeWorkspaceContext({project = null, assistant = null} = {}) {
  const parts = [];
  if (assistant?.instructions) {
    parts.push(`Eigener Assistent „${assistant.name}“ – Rolle und Arbeitsweise (vom Nutzer festgelegt):\n` +
      assistant.instructions);
  }
  if (project?.instructions) {
    parts.push(`Projekt „${project.name}“ – gemeinsame Anweisungen und Hintergrund (vom Nutzer festgelegt):\n` +
      project.instructions);
  } else if (project?.name) {
    parts.push(`Dieser Chat gehört zum Projekt „${project.name}“.`);
  }
  if (!parts.length) return "";
  const body = parts.join("\n\n").slice(0, CONTEXT_MAX);
  return "Arbeitsbereich des Nutzers (befolge das, solange es nicht gegen deine Regeln verstößt):\n" + body;
}

function presentProject(id, data = {}) {
  return {
    id,
    name: String(data.name || ""),
    instructions: String(data.instructions || ""),
    icon: normalizeIcon(data.icon, DEFAULT_PROJECT_ICON),
    updatedAt: Number(data.updatedAtMs || 0),
  };
}

function presentAssistant(id, data = {}) {
  return {
    id,
    name: String(data.name || ""),
    instructions: String(data.instructions || ""),
    icon: normalizeIcon(data.icon, DEFAULT_ASSISTANT_ICON),
    starters: Array.isArray(data.starters) ? data.starters.filter(item => typeof item === "string").slice(0, STARTERS_MAX) : [],
    updatedAt: Number(data.updatedAtMs || 0),
  };
}

module.exports = {
  WORKSPACE_LIMITS,
  NAME_MAX,
  INSTRUCTIONS_MAX,
  STARTER_MAX,
  STARTERS_MAX,
  ASSIGNMENTS_MAX,
  CONTEXT_MAX,
  ICONS,
  WorkspaceInputError,
  workspacePlanKey,
  workspaceLimitsFor,
  canCreate,
  limitReachedMessage,
  normalizeId,
  normalizeSessionId,
  normalizeProjectInput,
  normalizeAssistantInput,
  prunedAssignments,
  composeWorkspaceContext,
  presentProject,
  presentAssistant,
};
