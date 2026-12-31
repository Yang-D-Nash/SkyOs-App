"use strict";

const {hash} = require("../security/paid-ai-period");
const {generateFreeLlmText: sendChatCompletion} = require("../security/freellmapi-text-transport");
const {fitAgentMessages} = require("../security/freellmapi-agent-route");
const {MODELS, productionEnabled, proEnabled} = require("./godai-policy");
const {consumeAdmission} = require("./godai-admission");

function legacyMode(env = process.env) {
  return env.GODAI_TEXT_MODE === undefined || env.GODAI_TEXT_MODE === "legacy";
}

function createGodaiGateway({getVirtualKey, getFreeService, HttpsError, env = process.env, send = sendChatCompletion}) {
  const unavailable = () => new HttpsError("unavailable", "Der KI-Dienst ist gerade nicht erreichbar.");
  function endpoint(raw) {
    let url;
    try { url = new URL(raw); } catch { throw unavailable(); }
    if (url.protocol !== "https:" || url.username || url.password || url.search || url.hash ||
        !["/", "/v1", "/v1/"].includes(url.pathname)) throw unavailable();
    return url.origin + "/v1";
  }
  function credentials() {
    if (!productionEnabled(env)) throw unavailable();
    const apiKey = getVirtualKey()?.trim();
    if (!apiKey || !/^sk-[A-Za-z0-9_-]{16,}$/.test(apiKey)) throw unavailable();
    return {baseUrl: endpoint(env.AI_GATEWAY_BASE_URL), apiKey};
  }
  function textTarget(alias) {
    if (!productionEnabled(env)) throw unavailable();
    if (alias === "free-model") {
      const {baseUrl, apiKey} = getFreeService?.() || {};
      if (!apiKey?.trim()) throw unavailable();
      const direct = endpoint(baseUrl);
      if (env.AI_GATEWAY_BASE_URL?.trim() && direct === endpoint(env.AI_GATEWAY_BASE_URL)) throw unavailable();
      return {baseUrl: direct, apiKey: apiKey.trim(), model: "auto"};
    }
    if (alias !== "pro-model" || !proEnabled(env)) throw unavailable();
    return {...credentials(), model: alias};
  }

  // No key or transport options are returned to the native clients, or placed in usage events.
  function requestOptions(request, {agent = false} = {}) {
    if (legacyMode(env)) return null;
    if (!request.auth?.uid || !request.app?.appId) throw new HttpsError("permission-denied", "App Check erforderlich.");
    if (!productionEnabled(env)) throw unavailable();
    // Until the independent spending gates are open even subscribed clients default to Free.
    const requested = request.data?.model === undefined && !proEnabled(env) ? "free-model" : request.data?.model;
    if (requested !== undefined && (typeof requested !== "string" || !Object.hasOwn(MODELS, requested)))
      throw new HttpsError("invalid-argument", "Ungültige Modellauswahl.");
    // Automation retries can have a fresh transport ID. Retain the operation's stable identity.
    const operation = agent && typeof request.data?.idempotencyKey === "string" ?
      request.data.idempotencyKey.trim() : "";
    const requestId = operation.length >= 8 && operation.length <= 128 ?
      hash(JSON.stringify(["agent", operation])) : request.data?.requestId;
    if (typeof requestId !== "string" || !/^[a-zA-Z0-9_.:-]{1,120}$/.test(requestId))
      throw new HttpsError("invalid-argument", "Ungültige Anfrage-ID.");
    // Namespace usage events too: two users may legitimately choose the same client request ID.
    return {requested, requestId: hash(JSON.stringify([request.auth.uid, requestId]))};
  }

  // Exactly one backend dispatch. The proxy owns the bounded second-provider attempt.
  async function complete({uid, usage, prompt, messages, maxOutputTokens, temperature, onChunk, totalTimeoutMs}) {
    const model = usage?.model;
    if (!uid || !Object.hasOwn(MODELS, model) || MODELS[model].provider !== usage?.provider ||
        !consumeAdmission(uid, usage)) throw unavailable();
    const limit = MODELS[model].output;
    const chat = messages || [{role: "user", content: prompt}];
    const bytes = chat.reduce((n, m) => n + Buffer.byteLength(m.content, "utf8"), 0);
    if (chat.length > 128 || bytes > 32_000) throw new HttpsError("invalid-argument",
      "Der Kontext ist zu lang. Bitte kürze deine Anfrage oder starte ein neues Gespräch.");
    try {
      return await send({...textTarget(model), user: model === "pro-model" ? hash(uid) : "", messages: chat,
        outputTokenCeiling: limit, maxOutputTokens, temperature, onChunk, totalTimeoutMs,
        production: true});
    } catch (error) {
      if (error?.message === "freellm_text_http_429") throw new HttpsError("resource-exhausted",
        "Der KI-Dienst ist gerade ausgelastet. Bitte versuche es später erneut.");
      throw unavailable();
    }
  }

  function agent({chat, uid, usage}) {
    return complete({uid, usage, messages: fitAgentMessages(chat, 32_000), maxOutputTokens: 1024, temperature: 0.65});
  }

  function mediaRoute(kind) {
    if (!productionEnabled(env)) return null;
    if (kind === "image" && env.GODAI_CLOUDFLARE_IMAGES_ENABLED === "true" &&
        env.GODAI_CLOUDFLARE_FREE_CONFIRMED === "true")
      return {...credentials(), model: "skydown-image", viaGateway: true};
    if (kind === "imageEdit" && env.GODAI_LOCAL_EDIT_ENABLED === "true")
      return {...credentials(), model: "skydown-image-edit", viaGateway: true};
    return null;
  }
  const imageTransport = sendImage => args => {
    if (legacyMode(env)) return sendImage(args);
    if (!args.user || !productionEnabled(env)) throw unavailable();
    return sendImage({...args, user: hash(args.user), unlimited: false});
  };
  return {requestOptions, complete, agent, mediaRoute, imageTransport,
    assertConfigured(alias) { textTarget(alias); }};
}

module.exports = {createGodaiGateway, legacyMode};
