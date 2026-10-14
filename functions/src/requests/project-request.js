"use strict";

const {HttpsError} = require("firebase-functions/v2/https");

const PROJECT_SERVICES = new Set([
  "video", "recording", "mixing", "mastering", "app_development", "ai_project", "undecided",
]);

function text(value, field, max, required = false) {
  if (value === undefined || value === null) value = "";
  if (typeof value !== "string" || value.trim().length > max || /\u0000/.test(value)) {
    throw new HttpsError("invalid-argument", `${field} ist ungueltig oder zu lang.`);
  }
  const result = value.trim();
  if (required && !result) throw new HttpsError("invalid-argument", `${field} fehlt.`);
  return result;
}

function normalizeProjectRequest(data) {
  const requestId = text(data.clientRequestId, "Anfragekennung", 36, true);
  if (!/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(requestId)) {
    throw new HttpsError("invalid-argument", "Anfragekennung muss eine UUID v4 sein.");
  }
  const input = data.project;
  if (!input || typeof input !== "object" || Array.isArray(input)) {
    throw new HttpsError("invalid-argument", "Projektangaben fehlen.");
  }
  const service = text(input.service, "Leistung", 32, true);
  if (!PROJECT_SERVICES.has(service)) throw new HttpsError("invalid-argument", "Leistung ist ungueltig.");
  return {
    clientRequestId: requestId.toLowerCase(),
    project: {
      service,
      description: text(input.description, "Projektbeschreibung", 2500, true),
      scope: text(input.scope, "Umfang", 500),
      preferredTiming: text(input.preferredTiming, "Wunschtermin", 160),
      budgetNote: text(input.budgetNote, "Budgetrahmen", 160),
    },
  };
}

function formatProjectRequestNotification(requestId, data) {
  const {contact, project} = data;
  return {
    subject: `Neue Projektanfrage: ${project.service}`,
    replyTo: contact.email,
    text: [
      "Neue unverbindliche Projektanfrage", `Anfrage-ID: ${requestId}`,
      `Name: ${contact.name}`, `E-Mail: ${contact.email}`,
      `Leistung: ${project.service}`, "", project.description, "",
      `Umfang: ${project.scope || "Noch offen"}`,
      `Wunschtermin (nicht bestaetigt): ${project.preferredTiming || "Noch offen"}`,
      `Budgetangabe (kein Angebot): ${project.budgetNote || "Noch offen"}`,
    ].join("\n"),
  };
}

module.exports = {normalizeProjectRequest, formatProjectRequestNotification};
