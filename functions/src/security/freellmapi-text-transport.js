"use strict";

// Self-hosted FreeLLMAPI gateway (OpenAI-compatible /v1/chat/completions, model "auto").
// The key lives only in Secret Manager (FREELLMAPI_API_KEY); the app never sees it.
// Provider response bodies are never returned or logged (they can echo prompts).
const MAX_PROMPT_BYTES = 32000;
const MAX_MESSAGES_BYTES = 48000;
const MESSAGE_ROLES = new Set(["system", "user", "assistant"]);
const MAX_OUTPUT_TOKENS = 1024;
// Ausnahme nur auf ausdrücklichen Wunsch (Co-Writer: lange Strophen/Feedback als JSON). Standard bleibt 1024.
const MAX_OUTPUT_TOKENS_CEILING = 2048;
const TIMEOUT_MS = 25000;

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
  model = "auto", onChunk = null, outputTokenCeiling = MAX_OUTPUT_TOKENS, fetchImpl = fetch}) {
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
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), TIMEOUT_MS);
  let reader;
  try {
    const response = await fetchImpl(`${base}/chat/completions`, {method: "POST", signal: controller.signal,
      headers: {"Authorization": `Bearer ${apiKey.trim()}`, "Content-Type": "application/json"},
      body: JSON.stringify(body)});
    if (!response.ok) {
      await response.body?.cancel();
      throw new Error(`freellm_text_http_${response.status}`);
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
    controller.abort();
    if (reader) { try { await reader.cancel(); } catch { /* closed */ } reader.releaseLock(); }
  }
}

module.exports = {generateFreeLlmText, freeLlmConfigured, normalizedBaseUrl, MAX_MESSAGES_BYTES};
