"use strict";

const {runAuthorizedAiText, deliverAiTextChunk} = require("../security/ai-text-stream");
const {withLocalAiTextTiming} = require("./text-latency-timing");

function createAiTextCallableHandler({
  assertCallableSecurity, assertAccountWritesAllowed, loadAiRuntimeSettings, parseInput,
  normalizeAiExperienceLevel, resolveAiTextModelForLevel, freeAiRoute, paidAiFallbackAllowed,
  resolveWorkspace, authorizeAiUsage, generateAiTextReply, refundAiTextUsage,
  constants, HttpsError, nonEmptyString, aiLevelRequestWeightMultiplier,
}, timingOptions) {
  return withLocalAiTextTiming(async (request, response, timing) => {
    const auth = request.auth;
    await assertCallableSecurity(request, "generateAiText");
    const [, runtimeSettings] = await Promise.all([assertAccountWritesAllowed(auth?.uid), loadAiRuntimeSettings()]);
    if (runtimeSettings.bot.killSwitchEnabled) {
      throw new HttpsError("permission-denied", "Der Skydown Bot ist owner-seitig pausiert.");
    }
    const input = parseInput(request.data);
    const aiLevel = normalizeAiExperienceLevel(input.aiLevel);
    const selectedModel = resolveAiTextModelForLevel(aiLevel, runtimeSettings);
    // Keep the owner-approved free gateway route and its existing provider policy.
    // Refuse before authorizing so a disallowed paid route does not consume quota.
    const useFreeLlm = Boolean(freeAiRoute("chat"));
    if (!useFreeLlm && !paidAiFallbackAllowed()) {
      throw new HttpsError("unavailable", constants.paidFallbackOffMessage);
    }
    timing?.mark("security");

    const workspace = await resolveWorkspace({
      uid: auth?.uid, sessionId: input.sessionId, projectId: input.projectId, assistantId: input.assistantId,
    });
    timing?.mark("workspace");
    let deliveredText = false;
    const {usage, result} = await runAuthorizedAiText({
      authorize: () => authorizeAiUsage({
        auth,
        kind: constants.textKind,
        // The free route keeps the established policy key without a paid reservation.
        provider: "google_vertex",
        model: selectedModel,
        eventType: "bot_text_generation",
        sourceRoute: "callable.generateAiText",
        functionName: "generateAiText",
        featureClass: constants.textFeatureClass,
        resultType: "text",
        requestWeight: aiLevelRequestWeightMultiplier(aiLevel),
        aiLevel,
        estimatedCostMicros: useFreeLlm ? 0 : constants.textRouteReservation,
        zeroCostRoute: useFreeLlm,
        burstCallable: "generateAiText",
        estimateCurrency: "EUR",
        boundedTextRoute: !useFreeLlm,
        requestId: nonEmptyString(request.data?.requestId) || "",
        accountWritesChecked: true,
      }),
      generate: (usage) => {
        timing?.mark("admission");
        return generateAiTextReply({
          prompt: input.prompt, mode: input.mode, aiLevel, selectedModel, runtimeSettings, usage, auth,
          useFreeLlm, workspaceContext: workspace.context, appLanguage: input.appLanguage, timing,
          onChunk: request.acceptsStreaming ? (chunk) => {
            deliveredText = true;
            const delivery = deliverAiTextChunk(response, chunk);
            if (!timing || typeof chunk?.delta !== "string" || !chunk.delta.trim()) return delivery;
            return delivery.then(() => timing.mark("first_chunk"));
          } : null,
        });
      },
      // Refund only without a streamed attempt, as in the existing callable.
      refund: (usage) => deliveredText ? null : refundAiTextUsage(auth?.uid, usage),
    });
    await workspace.record();

    return {
      reply: result.reply,
      mode: input.mode,
      botDecision: result.decision,
      historyRetentionDays: usage.historyRetentionDays,
      usage: {
        kind: usage.kind,
        featureClass: usage.featureClass,
        remainingForKind: usage.remainingForKind,
        limitForKind: usage.limitForKind,
        remainingForLevel: usage.remainingForLevel,
        limitForLevel: usage.limitForLevel,
        aiLevel: usage.aiLevel,
        warningLevel: usage.warningLevel || "ok",
        guardrailHints: usage.guardrailHints || {},
        effectiveEntitlement: usage.effectiveEntitlement || null,
        decision: usage.decision || null,
      },
    };
  }, timingOptions);
}

module.exports = {createAiTextCallableHandler};
