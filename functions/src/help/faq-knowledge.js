"use strict";
const catalog = require("./app-faq.json");
function faqPrompt() {
  return [
    `Skydown App-Hilfe; kuratierter Stand ${catalog.version}.`,
    "Dies sind allgemeine Abläufe, keine Livekontodaten. Bei Widerspruch zu verifizierten aktuellen Daten den Widerspruch offen nennen.",
    "Keine Bestell-/Abo-/Versand-/Erstattungsbestätigung aus dieser Wissensbasis ableiten. Keine fremden Künstler anhand gleicher Namen zuordnen.",
    "Keine Supportverfügbarkeit, rechtliche Garantie oder unbekannte Preise erfinden. Bei Unsicherheit Supportkontakt anbieten.",
    ...catalog.entries.map(entry => `Frage: ${entry.question}\nAntwort: ${entry.answer}`),
  ].join("\n\n");
}
module.exports = {faqPrompt};
