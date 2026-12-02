"use strict";

const catalog = require("./production-packages.json");
const {HttpsError} = require("firebase-functions/v2/https");

const KIND = "production_package_inquiry";
const packages = new Map(catalog.bereiche.flatMap((group) =>
  group.pakete.map((item) => [item.id, {item, route: group.bereich}])));

function normalizePackageInquiry(payload, auth) {
  const uid = auth?.uid;
  const email = auth?.token?.email;
  if (!uid || auth?.token?.email_verified !== true || typeof email !== "string" ||
      email.length > 254 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    throw new HttpsError("failed-precondition", "Bitte bestätige zuerst deine Konto-E-Mail.");
  }
  const entry = typeof payload.packageId === "string" && packages.get(payload.packageId);
  if (!entry || payload.catalogVersion !== catalog.stand) {
    throw new HttpsError("failed-precondition", "Dieses Paket ist nicht aktuell. Bitte prüfe die Paketübersicht.");
  }
  const id = payload.clientRequestId;
  if (typeof id !== "string" || !/^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i.test(id)) {
    throw new HttpsError("invalid-argument", "Ungültige Anfragekennung.");
  }
  const limits = {
    project: 1200, deliverables: 600, date: 120,
    ...(entry.route === "Vor Ort" ? {location: 200, participants: 300} : {rawMinutes: 5, cameraCount: 2}),
  };
  const input = payload.fields;
  if (!input || typeof input !== "object" || Array.isArray(input) ||
      Object.keys(input).length !== Object.keys(limits).length) {
    throw new HttpsError("invalid-argument", "Bitte prüfe deine Angaben.");
  }
  const fields = Object.fromEntries(Object.entries(limits).map(([key, max]) => {
    const value = typeof input[key] === "string" ? input[key].trim() : "";
    if (!value || value.length > max || value.includes("\u0000") ||
        (["rawMinutes", "cameraCount"].includes(key) && !/^[1-9][0-9]*$/.test(value))) {
      throw new HttpsError("invalid-argument", "Bitte prüfe deine Angaben.");
    }
    return [key, value];
  }));
  const {id: packageId, name, preis, ab, steuer, umfang, lieferung, korrekturen, hinweis} = entry.item;
  return {
    kind: KIND,
    clientRequestId: id.toLowerCase(),
    authUid: uid,
    contact: {email: email.toLowerCase()},
    fields,
    packageSnapshot: {
      id: packageId, name, preis, priceCents: preis === null ? null : preis * 100,
      currency: "EUR", ab, steuer, umfang, lieferung, korrekturen, hinweis,
      route: entry.route, catalogVersion: catalog.stand,
    },
  };
}

function formatPackageNotification(requestId, data) {
  const p = data.packageSnapshot;
  const price = p.preis === null ? "auf Anfrage" : `${p.ab ? "ab " : ""}${p.preis} € ${p.steuer}`;
  const labels = {
    project: "Projekt", deliverables: "Gewünschte Fassungen", date: "Termin",
    location: "Ort", participants: "Beteiligte", rawMinutes: "Rohminuten", cameraCount: "Kamerazahl",
  };
  return {
    replyTo: data.contact.email,
    subject: `Unverbindliche SKYDOWN-Anfrage: ${p.name}`,
    text: [
      `Anfrage: ${requestId}`, `Paket: ${p.name} (${p.id})`, `Orientierungspreis: ${price}`,
      `Du bekommst: ${p.lieferung}`, `Umfang: ${p.umfang}`,
      `Korrekturen: ${p.korrekturen === "–" ? "wird im konkreten Angebot festgelegt" : p.korrekturen}`,
      ...(p.hinweis ? [`Hinweis: ${p.hinweis}`] : []),
      ...Object.entries(labels).filter(([key]) => Object.hasOwn(data.fields, key))
        .map(([key, label]) => `${label}: ${data.fields[key]}`),
    ].join("\n"),
  };
}

module.exports = {KIND, normalizePackageInquiry, formatPackageNotification};
