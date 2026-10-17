"use strict";

const crypto = require("crypto");

// No Firebase dependency: all public inputs cross this boundary before path construction.
function identifier(value, HttpsError) {
  if (typeof value !== "string" || !/^[A-Za-z0-9_-]{1,128}$/.test(value)) {
    throw new HttpsError("invalid-argument", "Ungültige Chat-Referenz.");
  }
  return value;
}

function text(value, max, HttpsError) {
  if (typeof value !== "string" || !value.trim() || value.trim().length > max ||
      /[\u0000-\u0008\u000b\u000c\u000e-\u001f]/.test(value)) {
    throw new HttpsError("invalid-argument", `Bitte 1 bis ${max} Zeichen eingeben.`);
  }
  return value.trim();
}

function handle(value, HttpsError) {
  const result = typeof value === "string" ? value.trim().toLowerCase() : "";
  if (!/^[a-z0-9][a-z0-9_]{3,23}$/.test(result)) {
    throw new HttpsError("invalid-argument", "Chatname: 4–24 Zeichen, a–z, 0–9 und Unterstrich.");
  }
  return result;
}

function pairID(first, second) {
  return crypto.createHash("sha256").update(JSON.stringify([first, second].sort())).digest("hex");
}

function pageCursor(value, HttpsError) {
  if (value == null) return null;
  if (typeof value !== "string" || !/^\d{10,16}_[a-f0-9]{64}$/.test(value)) {
    throw new HttpsError("invalid-argument", "Ungültiger Chat-Cursor.");
  }
  const [time, id] = value.split("_");
  if (!Number.isSafeInteger(Number(time))) throw new HttpsError("invalid-argument", "Ungültiger Chat-Cursor.");
  return {time: Number(time), id};
}

module.exports = {identifier, text, handle, pairID, pageCursor};
