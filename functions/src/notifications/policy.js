"use strict";
const {createHash} = require("node:crypto");
const categories = ["chats", "orders", "support"];
const copy = {
  chat_message: ["chats", "Neue Nachricht", "Du hast eine neue Nachricht."],
  chat_request: ["chats", "Neue Kontaktanfrage", "Eine Kontaktanfrage wartet auf dich."],
  chat_accepted: ["chats", "Kontaktanfrage angenommen", "Ihr könnt jetzt miteinander schreiben."],
  order_paid: ["orders", "Zahlung bestätigt", "Deine Zahlung wurde bestätigt. Den aktuellen Stand findest du in deiner Bestellung."],
  order_preparing: ["orders", "Bestellung in Bearbeitung", "Deine Bestellung wird bearbeitet."],
  order_ordered: ["orders", "Produktion veranlasst", "Die Produktion deiner Bestellung wurde veranlasst."],
  order_shipped: ["orders", "Bestellung versendet", "Neue Versandinformationen sind verfügbar."],
  order_tracking_updated: ["orders", "Versanddaten aktualisiert", "Die Versandinformationen deiner Bestellung wurden aktualisiert."],
  order_completed: ["orders", "Bestellung abgeschlossen", "Die Bearbeitung deiner Bestellung wurde als abgeschlossen markiert. Dies ist kein Zustellnachweis."],
  order_refunded: ["orders", "Erstattung bestätigt", "Für deine Bestellung wurde eine Erstattung bestätigt."],
  order_cancelled: ["orders", "Bestellung storniert", "Der Status deiner Bestellung wurde aktualisiert."],
  support_reply: ["support", "Antwort vom Support", "Für dein Anliegen liegt eine neue Antwort vor."],
};
const hash = (...parts) => createHash("sha256").update(JSON.stringify(parts)).digest("hex");
const validID = value => typeof value === "string" && /^[A-Za-z0-9_-]{1,128}$/.test(value);
const validEventID = value => typeof value === "string" && /^[a-f0-9]{64}$/.test(value);
function preferences(value = {}) {
  return Object.fromEntries(categories.map(key => [key, value[key] === true]));
}
function envelope(value) {
  if (!value || value.v !== "1" || !validEventID(value.eventId) || !validID(value.uid)) return null;
  return {v: "1", eventId: value.eventId, uid: value.uid};
}
function event(uid, kind, reference, revision, now) {
  if (!validID(uid) || !validID(reference) || !copy[kind]) throw new Error("invalid_notification_event");
  return {id: hash(uid, kind, reference, String(revision)), uid, kind, reference,
    category: copy[kind][0], title: copy[kind][1], body: copy[kind][2], createdAt: now, read: false};
}
module.exports = {categories, copy, hash, validID, validEventID, preferences, envelope, event};
