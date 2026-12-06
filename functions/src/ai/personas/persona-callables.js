"use strict";

// Callables der Personen-Auswahl. index.js verdrahtet nur; alle Abhängigkeiten kommen von dort herein.
//   manageAiPersonas  Owner: Personen anlegen, Referenz hochladen, freigeben, sperren, archivieren
//   listAiPersonas    angemeldete Nutzer: freigegebene, für sie sichtbare Personen (Name + Vorschaubild)
//   generateVisual    Personenzweig von generateAiVisual
const {createPersonaStore} = require("./persona-store");
const {manageAiPersonas, listSelectablePersonas, resolvePersonaReference} = require("./persona-handlers");
const {preparePersonaVisual, runPersonaVisual, isPersonaError} = require("./persona-visual");
const {composeReferenceSheet} = require("./persona-sheet");

const EDIT_MODEL_LABEL = "skydown-image-edit";

function createPersonaCallables(deps) {
  const {admin, HttpsError, logger, assertCallableSecurity, assertOwner, assertAccountWritesAllowed,
    privilegedAccess, loadUserData, freeAiRoute, authorizeAiUsage, usageKinds, featureClasses,
    levelWeight, buildBotDecision, defaultRole, generateImage, presentGatewayError} = deps;

  const store = () => createPersonaStore({db: admin.firestore(), bucket: admin.storage().bucket()});

  function present(error, fallbackMessage) {
    if (error instanceof HttpsError) return error;
    if (isPersonaError(error)) return new HttpsError(error.code, error.message, {reason: error.reason});
    logger.error("AI persona request failed unexpectedly.", {error: error instanceof Error ? error.message : `${error}`});
    return new HttpsError("internal", fallbackMessage);
  }

  // Owner sieht alles. Crew = Rolle Admin plus Kontingentmodell "Internal Team" (wie im Gateway).
  async function viewerFor(auth) {
    if (!auth?.uid) return {isOwner: false, isTeam: false};
    if (await privilegedAccess.isOwner(auth)) return {isOwner: true, isTeam: true};
    if (await privilegedAccess.role(auth) !== "admin") return {isOwner: false, isTeam: false};
    const user = await loadUserData(auth.uid);
    return {isOwner: false, isTeam: user?.aiLimits?.quotaPlan === "internal_team"};
  }

  async function manage(request) {
    await assertCallableSecurity(request, "manageAiPersonas");
    await assertOwner(request.auth);
    try {
      return await manageAiPersonas({store: store(), data: request.data, uid: request.auth.uid});
    } catch (error) {
      throw present(error, "Die Personen-Verwaltung konnte das gerade nicht speichern.");
    }
  }

  async function list(request) {
    await assertCallableSecurity(request, "listAiPersonas");
    if (!request.auth?.uid) throw new HttpsError("unauthenticated", "Bitte melde dich an, um die KI zu nutzen.");
    try {
      return await listSelectablePersonas({store: store(), viewer: await viewerFor(request.auth)});
    } catch (error) {
      throw present(error, "Die Personen konnten gerade nicht geladen werden.");
    }
  }

  function usagePayload(usage) {
    return {kind: usage.kind, featureClass: usage.featureClass, remainingForKind: usage.remainingForKind,
      limitForKind: usage.limitForKind, remainingForLevel: usage.remainingForLevel, limitForLevel: usage.limitForLevel,
      aiLevel: usage.aiLevel, warningLevel: usage.warningLevel || "ok", guardrailHints: usage.guardrailHints || {},
      effectiveEntitlement: usage.effectiveEntitlement || null, decision: usage.decision || null};
  }

  /** Personenzweig von generateAiVisual. Erst Route und Referenz prüfen, dann Kontingent buchen. */
  async function generateVisual({request, input, aiLevel, runtimeSettings}) {
    if (!request.auth?.uid) throw new HttpsError("unauthenticated", "Bitte melde dich an, um die KI zu nutzen.");
    const uid = request.auth.uid;
    let prepared;
    try {
      prepared = await preparePersonaVisual({personaId: input.personaId, scene: input.prompt,
        route: freeAiRoute("imageEdit"),
        resolveReference: async personaId => resolvePersonaReference({store: store(), personaId,
          viewer: await viewerFor(request.auth), composeSheet: composeReferenceSheet})});
    } catch (error) {
      throw present(error, "Das Personenbild konnte gerade nicht vorbereitet werden.");
    }
    const usage = await authorizeAiUsage({
      auth: request.auth, kind: usageKinds.visual, provider: "freellmapi", model: EDIT_MODEL_LABEL,
      eventType: "bot_visual_generation", sourceRoute: "callable.generateAiVisual.persona",
      functionName: "generateAiVisual", featureClass: featureClasses.image, resultType: "image",
      requestWeight: 2 * levelWeight(aiLevel), aiLevel, estimatedCostMicros: 0, zeroCostRoute: true,
      burstCallable: "generateAiVisual", requestId: typeof request.data?.requestId === "string" ? request.data.requestId : "",
    });
    let result;
    try {
      result = await runPersonaVisual({prepared, userId: uid, unlimited: usage?.gatewayUnlimited === true,
        generateImage, presentGatewayError, logger});
    } catch (error) {
      throw present(error, "Das Personenbild konnte gerade nicht erzeugt werden.");
    }
    const decision = buildBotDecision({
      state: "complete", route: "visual", routeReason: "Personenbild aus freigegebener Referenz bearbeitet.",
      summary: "Bildbearbeitung mit freigegebener Person.", runtimeSettings, model: EDIT_MODEL_LABEL,
      provider: "freellmapi", diagnostics: [`persona=${result.persona.personaId}`], role: usage.role || defaultRole,
    });
    return {
      text: `Bild mit ${result.persona.displayName} erstellt.`,
      ...result.image,
      persona: result.persona,
      decision,
      botDecision: decision,
      historyRetentionDays: usage.historyRetentionDays,
      usage: usagePayload(usage),
    };
  }

  return {manage, list, generateVisual, viewerFor};
}

module.exports = {createPersonaCallables};
