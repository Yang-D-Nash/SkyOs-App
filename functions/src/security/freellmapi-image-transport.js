"use strict";

// Self-hosted FreeLLMAPI gateway: OpenAI-compatible /v1/images/generations (model "auto").
// Returns {imageBase64, mimeType}. URL results are fetched once over https with a size cap.
// Optional `image` (data: URL) turns the call into an edit of that source image (FreeLLMAPI >= 0.16.64 routes it
// only to providers that accept a source image; the gateway alias skydown-image-edit has no fallbacks).
// Provider response bodies are never returned or logged.
const {normalizedBaseUrl} = require("./freellmapi-text-transport");

const MAX_PROMPT_CHARS = 4000;
const MAX_IMAGE_BYTES = 8 * 1024 * 1024;
const MAX_SOURCE_DATA_URL_CHARS = 8 * 1024 * 1024;
const TIMEOUT_MS = 100000;
// Personenbilder (lokales FLUX auf dem Mac, dahinter Ersatz) dürfen länger brauchen; die Callable hat 120 s.
const MAX_TIMEOUT_MS = 110000;

function sniffMime(buffer, fallback = "image/png") {
  if (buffer.length > 3 && buffer[0] === 0xff && buffer[1] === 0xd8) return "image/jpeg";
  if (buffer.length > 8 && buffer.toString("ascii", 1, 4) === "PNG") return "image/png";
  if (buffer.length > 12 && buffer.toString("ascii", 8, 12) === "WEBP") return "image/webp";
  return fallback;
}

async function generateFreeLlmImage({baseUrl, apiKey, prompt, model = "auto", user = "", unlimited = false,
  image = null, timeoutMs = TIMEOUT_MS, fetchImpl = fetch}) {
  const base = normalizedBaseUrl(baseUrl);
  if (!base) throw new Error("freellm_image_base_url_invalid");
  if (typeof apiKey !== "string" || !apiKey.trim()) throw new Error("freellm_image_credentials_missing");
  if (typeof prompt !== "string" || !prompt.trim()) throw new Error("freellm_image_prompt_invalid");
  if (image !== null && (typeof image !== "string" || !/^data:image\/(jpeg|png);base64,/.test(image) ||
      image.length > MAX_SOURCE_DATA_URL_CHARS)) throw new Error("freellm_image_source_invalid");
  const gatewayUser = typeof user === "string" ? user.trim() : "";
  const controller = new AbortController();
  const limit = Number.isFinite(timeoutMs) ? Math.min(Math.max(timeoutMs, 1000), MAX_TIMEOUT_MS) : TIMEOUT_MS;
  const timer = setTimeout(() => controller.abort(), limit);
  try {
    const response = await fetchImpl(`${base}/images/generations`, {method: "POST", signal: controller.signal,
      headers: {"Authorization": `Bearer ${apiKey.trim()}`, "Content-Type": "application/json"},
      body: JSON.stringify({model, prompt: prompt.slice(0, MAX_PROMPT_CHARS), n: 1, response_format: "b64_json",
        ...(image ? {image} : {}),
        // LiteLLM gateway: Firebase UID for per-user limits (OpenAI "user" field).
        ...(gatewayUser ? {user: gatewayUser} : {}),
        ...(gatewayUser && unlimited === true ? {metadata: {skydown_unlimited: true}} : {})})});
    if (!response.ok) {
      if (gatewayUser && response.status < 500) {
        const rejection = await require("./ai-gateway-route").gatewayRejection(response);
        if (rejection) throw rejection;
      }
      await response.body?.cancel().catch(() => {});
      throw new Error(`freellm_image_http_${response.status}`);
    }
    const json = await response.json();
    const item = Array.isArray(json?.data) ? json.data[0] : null;
    if (typeof item?.b64_json === "string" && item.b64_json.length > 0) {
      const buffer = Buffer.from(item.b64_json, "base64");
      if (!buffer.length || buffer.length > MAX_IMAGE_BYTES) throw new Error("freellm_image_size_invalid");
      return {imageBase64: buffer.toString("base64"), mimeType: sniffMime(buffer)};
    }
    if (typeof item?.url === "string" && /^https:\/\//.test(item.url)) {
      const image = await fetchImpl(item.url, {signal: controller.signal});
      if (!image.ok) {
        await image.body?.cancel();
        throw new Error(`freellm_image_fetch_${image.status}`);
      }
      const declared = Number(image.headers?.get?.("content-length") || 0);
      if (declared > MAX_IMAGE_BYTES) throw new Error("freellm_image_size_invalid");
      const buffer = Buffer.from(await image.arrayBuffer());
      if (!buffer.length || buffer.length > MAX_IMAGE_BYTES) throw new Error("freellm_image_size_invalid");
      const type = String(image.headers?.get?.("content-type") || "").split(";")[0].trim();
      return {imageBase64: buffer.toString("base64"),
        mimeType: type.startsWith("image/") ? type : sniffMime(buffer)};
    }
    throw new Error("freellm_image_empty_response");
  } finally {
    clearTimeout(timer);
    controller.abort();
  }
}

module.exports = {generateFreeLlmImage};
