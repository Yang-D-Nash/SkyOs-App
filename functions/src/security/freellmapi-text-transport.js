"use strict";

// Self-hosted FreeLLMAPI gateway (OpenAI-compatible /v1/chat/completions, model "auto").
// The key lives only in Secret Manager (FREELLMAPI_API_KEY); the app never sees it.
// Provider response bodies are never returned or logged (they can echo prompts).
const MAX_PROMPT_BYTES = 32000;
const MAX_MESSAGES_BYTES = 48000;
const MESSAGE_ROLES = new Set(["system", "user", "assistant"]);
const MAX_OUTPUT_TOKENS = 1024;
// Ausnahme nur auf ausdrücklichen Wunsch (Co-Writer: lange Strophen/Feedback als JSON; Chat: vollständige
// Antworten, src/ai/text-quality.js). Standard bleibt 1024.
const MAX_OUTPUT_TOKENS_CEILING = 8192;
// Owner 04.12. („keine Wartezeiten, stabil“): no total cap that cuts a streaming answer mid-sentence.
// The first token must arrive soon (a stuck provider frees the retry), then only silence between chunks aborts;
// the total cap stays below the 60 s function timeout. Callers with a longer function timeout (chat: 180 s)
// pass `totalTimeoutMs`.
const FIRST_TOKEN_TIMEOUT_MS = 15000;
const IDLE_TIMEOUT_MS = 15000;
const TOTAL_TIMEOUT_MS = 50000;
// Errors that a second gateway attempt cannot fix.
const PERMANENT_ERRORS = new Set(["freellm_text_context_limit", "freellm_text_messages_missing",
  "freellm_text_base_url_invalid", "freellm_text_credentials_missing"]);

function normalizedBaseUrl(value) {
  const raw = typeof value === "string" ? value.trim().replace(/\/+$/, "") : "";
  if (!/^https:\/\/[^\s/]+(\/[^\s]*)?$/.test(raw)) return "";
  return raw.endsWith("/v1") ? raw : `${raw}/v1`;
}

function freeLlmConfigured({baseUrl, apiKey}) {
  return Boolean(normalizedBaseUrl(baseUrl)) && typeof apiKey === "string" && apiKey.trim().length > 0;
}

// Chat-style input (system + history + user) for multi-turn callers such as the agent.
function boundedChatMessages(messages) {
  if (!Array.isArray(messages) || messages.length === 0) throw new Error("freellm_text_messages_missing");
  const out = [];
  let bytes = 0;
  for (const message of messages) {
    const role = message?.role;
    const content = typeof message?.content === "string" ? message.content.trim() : "";
    if (!MESSAGE_ROLES.has(role) || !content) continue;
    bytes += Buffer.byteLength(content, "utf8");
    out.push({role, content});
  }
  if (!out.some(message => message.role === "user")) throw new Error("freellm_text_messages_missing");
  if (bytes > MAX_MESSAGES_BYTES) throw new Error("freellm_text_context_limit");
  return out;
}

async function generateFreeLlmText({baseUrl, apiKey, prompt, messages = null, maxOutputTokens, temperature,
  model = "auto", user = "", unlimited = false, onChunk = null, outputTokenCeiling = MAX_OUTPUT_TOKENS, totalTimeoutMs = TOTAL_TIMEOUT_MS,
  fetchImpl = fetch}) {
  const base = normalizedBaseUrl(baseUrl);
  if (!base) throw new Error("freellm_text_base_url_invalid");
  if (typeof apiKey !== "string" || !apiKey.trim()) throw new Error("freellm_text_credentials_missing");
  let chat;
  if (messages) {
    chat = boundedChatMessages(messages);
  } else {
    if (typeof prompt !== "string" || !prompt.trim() || Buffer.byteLength(prompt, "utf8") > MAX_PROMPT_BYTES) {
      throw new Error("freellm_text_context_limit");
    }
    chat = [{role: "user", content: prompt}];
  }
  const body = {
    model,
    messages: chat,
    max_tokens: Math.min(Math.min(MAX_OUTPUT_TOKENS_CEILING, outputTokenCeiling),
        Number.isSafeInteger(maxOutputTokens) && maxOutputTokens > 0 ? maxOutputTokens : MAX_OUTPUT_TOKENS),
    stream: Boolean(onChunk),
  };
  if (Number.isFinite(temperature)) body.temperature = temperature;
  // LiteLLM gateway: Firebase UID for per-user limits (OpenAI "user" field).
  if (typeof user === "string" && user.trim()) body.user = user.trim();
  // Owner/Crew: the gateway skips its per-user limits (trusted because only the server holds the gateway key).
  if (body.user && unlimited === true) body.metadata = {skydown_unlimited: true};
  const controller = new AbortController();
  const totalMs = Number.isSafeInteger(totalTimeoutMs) && totalTimeoutMs > 0 ? totalTimeoutMs : TOTAL_TIMEOUT_MS;
  const total = setTimeout(() => controller.abort(), totalMs);
  let timer = setTimeout(() => controller.abort(), onChunk ? FIRST_TOKEN_TIMEOUT_MS : totalMs);
  const rearm = () => { clearTimeout(timer); timer = setTimeout(() => controller.abort(), IDLE_TIMEOUT_MS); };
  let reader;
  try {
    const response = await fetchImpl(`${base}/chat/completions`, {method: "POST", signal: controller.signal,
      headers: {"Authorization": `Bearer ${apiKey.trim()}`, "Content-Type": "application/json"},
      body: JSON.stringify(body)});
    if (!response.ok) {
      if (body.user && response.status < 500) {
        const rejection = await require("./ai-gateway-route").gatewayRejection(response);
        if (rejection) throw rejection;
      }
      await response.body?.cancel().catch(() => {});
      const failure = new Error(`freellm_text_http_${response.status}`);
      if (body.user) failure.viaGateway = true;
      throw failure;
    }
    let text = "";
    if (!onChunk) {
      const json = await response.json();
      text = json?.choices?.[0]?.message?.content ?? "";
      if (typeof text !== "string") text = "";
    } else {
      if (!response.body) throw new Error("freellm_text_stream_missing");
      reader = response.body.getReader();
      const decoder = new TextDecoder();
      let pending = "";
      const line = async value => {
        const trimmed = value.trim();
        if (!trimmed.startsWith("data:")) return;
        const data = trimmed.slice(5).trim();
        if (!data || data === "[DONE]") return;
        const frame = JSON.parse(data);
        if (frame.error) throw new Error("freellm_text_provider_error");
        const delta = frame.choices?.[0]?.delta?.content;
        if (typeof delta === "string" && delta) {
          rearm();
          text += delta;
          await onChunk({delta});
        }
      };
      while (true) {
        const {done, value} = await reader.read();
        if (done) break;
        pending += decoder.decode(value, {stream: true});
        if (pending.length > 262144) throw new Error("freellm_text_frame_limit");
        let split;
        while ((split = pending.indexOf("\n")) >= 0) {
          await line(pending.slice(0, split)); pending = pending.slice(split + 1);
        }
      }
      pending += decoder.decode();
      if (pending.trim()) await line(pending);
    }
    if (!text.trim()) throw new Error("freellm_text_empty_response");
    return text.trim();
  } finally {
    clearTimeout(timer);
    clearTimeout(total);
    controller.abort();
    if (reader) { try { await reader.cancel(); } catch { /* closed */ } reader.releaseLock(); }
  }
}

// Gateway rejections (limits, login, 0-$ lock) and an exhausted gateway (429) are not fixed by retrying.
const isPermanentFreeLlmError = error => error instanceof Error && (PERMANENT_ERRORS.has(error.message) ||
  error.message.startsWith("ai_gateway_") || (Boolean(error.viaGateway) && error.message === "freellm_text_http_429"));

module.exports = {generateFreeLlmText, freeLlmConfigured, normalizedBaseUrl, isPermanentFreeLlmError, MAX_MESSAGES_BYTES};
