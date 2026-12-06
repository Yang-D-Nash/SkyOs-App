"use strict";

// Personenbild: freigegebene Referenz + Szene des Nutzers → Bildbearbeitungsmodell.
// Harte Regel: Ein Personenauftrag weicht nie auf ein Text-zu-Bild-Modell aus. Im Gateway läuft er über
// den eigenen Alias "skydown-image-edit" ohne Fallbacks. Direkt an FreeLLMAPI routet die API mit "image"
// nur zu Anbietern, die ein Quellbild annehmen. Fällt die Bearbeitung aus, gibt es einen klaren Fehler.
// Alle Abhängigkeiten werden hereingereicht (Route, Transport, Fehlerdarstellung).
const {personaScene, composePersonaEditPrompt, PersonaInputError} = require("./persona-policy");

const EDIT_UNAVAILABLE = "Die Bildbearbeitung mit Personen ist gerade nicht erreichbar. " +
  "Bitte später noch einmal versuchen. Bilder ohne Person gehen weiterhin.";

class PersonaVisualError extends Error {
  constructor(reason, message, code) {
    super(message);
    this.name = "PersonaVisualError";
    this.reason = reason;
    this.code = code;
  }
}

/** Vor der Kontingent-Buchung: Route und Referenz müssen da sein, sonst wird nichts verbraucht. */
async function preparePersonaVisual({personaId, scene, route, resolveReference}) {
  if (!route) throw new PersonaVisualError("persona_edit_unavailable", EDIT_UNAVAILABLE, "unavailable");
  personaScene(scene);
  const resolved = await resolveReference(personaId);
  const prompt = composePersonaEditPrompt(scene, {traits: resolved.traits, photoCount: resolved.photoCount,
    referenceKind: resolved.referenceKind});
  return {route, prompt, ...resolved};
}

async function runPersonaVisual({prepared, userId, unlimited, generateImage, presentGatewayError, logger}) {
  const {route, prompt, imageDataUrl, persona} = prepared;
  try {
    const image = await generateImage({baseUrl: route.baseUrl, apiKey: route.apiKey, model: route.model,
      user: route.viaGateway ? userId : "", unlimited: route.viaGateway && unlimited === true, prompt,
      image: imageDataUrl});
    return {image, persona};
  } catch (error) {
    logger?.warn?.("Persona image edit failed.", {viaGateway: route.viaGateway, personaId: persona.personaId,
      reason: error instanceof Error ? error.message : "unknown"});
    // Tageslimit, Minutenlimit, Login: dieselben klaren Meldungen wie bei normalen Bildern.
    const presented = route.viaGateway ? presentGatewayError(error) : null;
    if (presented) throw presented;
    throw new PersonaVisualError("persona_edit_unavailable", EDIT_UNAVAILABLE, "unavailable");
  }
}

const isPersonaError = error => error instanceof PersonaInputError || error instanceof PersonaVisualError;

module.exports = {preparePersonaVisual, runPersonaVisual, PersonaVisualError, isPersonaError, EDIT_UNAVAILABLE};
