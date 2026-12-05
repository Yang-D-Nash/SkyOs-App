"use strict";

// Route selection for the free AI path: the LiteLLM gateway (ops/ai-gateway) when configured, otherwise the
// FreeLLMAPI gateway directly (previous behaviour). The gateway key lives only in Secret Manager
// (AI_GATEWAY_API_KEY); every gateway call carries the Firebase UID as OpenAI "user" for per-user limits.
// No network IO here: callers pass the result to the existing FreeLLMAPI transports.
const {normalizedBaseUrl} = require("./freellmapi-text-transport");

// imageEdit: person images from an approved reference photo. Own gateway alias without text-to-image fallbacks.
const GATEWAY_MODELS = Object.freeze({chat: "skydown-chat", image: "skydown-image", imageEdit: "skydown-image-edit"});

function resolveAiRoute({kind, gatewayBaseUrl, gatewayApiKey, freeLlmBaseUrl, freeLlmApiKey}) {
  if (!Object.hasOwn(GATEWAY_MODELS, kind)) throw new Error("ai_route_kind_invalid");
  const gatewayUrl = typeof gatewayBaseUrl === "string" ? gatewayBaseUrl.trim() : "";
  if (gatewayUrl) {
    // A configured gateway is authoritative: never silently bypass its per-user limits.
    const key = typeof gatewayApiKey === "string" ? gatewayApiKey.trim() : "";
    if (!normalizedBaseUrl(gatewayUrl) || !key) return null;
    return {baseUrl: gatewayUrl, apiKey: key, model: GATEWAY_MODELS[kind], viaGateway: true};
  }
  const key = typeof freeLlmApiKey === "string" ? freeLlmApiKey.trim() : "";
  if (!normalizedBaseUrl(freeLlmBaseUrl) || !key) return null;
  return {baseUrl: freeLlmBaseUrl, apiKey: key, model: "auto", viaGateway: false};
}

// Transport arguments for a resolved route; the UID only goes to the LiteLLM gateway.
function gatewayTarget(route, userId = "") {
  if (!route) return null;
  return {baseUrl: route.baseUrl, apiKey: route.apiKey, model: route.model,
    user: route.viaGateway && typeof userId === "string" ? userId : ""};
}

// Reads the gateway's own rejection (skydown_guard.py) from a non-OK response. Only the known structured
// fields are kept; provider text is never returned or logged.
async function gatewayRejection(response) {
  let json = null;
  try { json = await response.json(); } catch { return null; }
  const fields = json?.error?.provider_specific_fields || json?.error || json?.detail || null;
  const code = typeof fields?.skydown_code === "string" ? fields.skydown_code : "";
  if (!/^[a-z_]{3,40}$/.test(code)) return null;
  const error = new Error(`ai_gateway_${code}`);
  const resetAt = typeof fields.reset_at === "string" ? Date.parse(fields.reset_at) : NaN;
  error.gatewayCode = code;
  if (Number.isFinite(resetAt)) error.resetAt = new Date(resetAt);
  return error;
}

const isAiGatewayError = error => error instanceof Error && error.message.startsWith("ai_gateway_");

function berlinTime(date) {
  return new Intl.DateTimeFormat("de-DE", {timeZone: "Europe/Berlin", hour: "2-digit", minute: "2-digit"}).format(date);
}

// Maps gateway outcomes to clear German messages. Returns null for errors the caller handles as before.
function presentAiGatewayError(error, HttpsError, {kind = "chat"} = {}) {
  const message = error instanceof Error ? error.message : "";
  const resetAt = error?.resetAt instanceof Date ? error.resetAt : null;
  switch (error?.gatewayCode) {
    case "daily_chat_limit":
    case "daily_image_limit": {
      const what = error.gatewayCode === "daily_image_limit" ? "Bilder" : "KI-Nachrichten";
      const reset = resetAt ? ` Ab ${berlinTime(resetAt)} Uhr geht es wieder.` : " Morgen geht es wieder.";
      return new HttpsError("resource-exhausted", `Dein Tageslimit für ${what} ist erreicht.${reset}`,
          {reason: error.gatewayCode, resetAt: resetAt ? resetAt.toISOString() : null});
    }
    case "minute_limit":
      return new HttpsError("resource-exhausted",
          "Zu viele KI-Anfragen in kurzer Zeit. In einer Minute geht es weiter.",
          {reason: "minute_limit", resetAt: resetAt ? resetAt.toISOString() : null});
    case "login_required":
      return new HttpsError("unauthenticated", "Bitte melde dich an, um die KI zu nutzen.");
    case "model_not_free":
      return new HttpsError("failed-precondition", "Diese KI-Funktion ist gerade gesperrt.");
    case "gateway_unavailable":
    case "gateway_not_ready":
      return new HttpsError("unavailable", "Die KI ist gerade kurz nicht erreichbar. Bitte versuch es gleich nochmal.");
    default:
      break;
  }
  if (/_http_429$/.test(message)) {
    return new HttpsError("resource-exhausted", kind === "image" ?
      "Die Bild-KI ist gerade ausgelastet. Bitte versuch es in ein paar Minuten nochmal." :
      "Die KI ist gerade ausgelastet. Bitte versuch es in einer Minute nochmal.", {reason: "busy"});
  }
  return null;
}

module.exports = {resolveAiRoute, gatewayTarget, gatewayRejection, isAiGatewayError, presentAiGatewayError, GATEWAY_MODELS};
