"use strict";

// Self-hosted FreeLLMAPI gateway: Bild lesen (Chat mit image_url-Teilen) und Audio transkribieren
// (/v1/audio/transcriptions, Whisper). Der Key bleibt im Secret Manager; Provider-Antworten werden weder
// zurückgegeben noch geloggt. Größen sind hart begrenzt, bevor etwas das Gateway erreicht.
const {normalizedBaseUrl} = require("./freellmapi-text-transport");

const MAX_IMAGE_BYTES = 2 * 1024 * 1024;
const MAX_AUDIO_BYTES = 6 * 1024 * 1024;
const IMAGE_TYPES = new Set(["image/jpeg", "image/png", "image/webp", "image/heic"]);
const AUDIO_TYPES = new Map([
  ["audio/mp4", "m4a"], ["audio/m4a", "m4a"], ["audio/x-m4a", "m4a"], ["audio/aac", "aac"],
  ["audio/mpeg", "mp3"], ["audio/wav", "wav"], ["audio/x-wav", "wav"], ["audio/webm", "webm"], ["audio/ogg", "ogg"],
]);
// "auto" zuerst; nimmt das Gateway es für Whisper nicht an, das kleinste freie Whisper-Modell.
const TRANSCRIPTION_MODELS = ["auto", "whisper-large-v3-turbo"];
const VISION_TIMEOUT_MS = 45000;
const AUDIO_TIMEOUT_MS = 90000;

function decodedMedia(base64, maxBytes, error) {
  if (typeof base64 !== "string" || !base64) throw new Error(error);
  const buffer = Buffer.from(base64, "base64");
  if (!buffer.length || buffer.length > maxBytes) throw new Error(error);
  return buffer;
}

function credentials(baseUrl, apiKey, prefix) {
  const base = normalizedBaseUrl(baseUrl);
  if (!base) throw new Error(`${prefix}_base_url_invalid`);
  if (typeof apiKey !== "string" || !apiKey.trim()) throw new Error(`${prefix}_credentials_missing`);
  return {base, authorization: `Bearer ${apiKey.trim()}`};
}

async function withTimeout(ms, run) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), ms);
  try {
    return await run(controller.signal);
  } finally {
    clearTimeout(timer);
    controller.abort();
  }
}

async function describeImageFreeLlm({baseUrl, apiKey, imageBase64, mimeType, instruction, fetchImpl = fetch}) {
  const {base, authorization} = credentials(baseUrl, apiKey, "freellm_vision");
  const type = IMAGE_TYPES.has(mimeType) ? mimeType : "image/jpeg";
  const buffer = decodedMedia(imageBase64, MAX_IMAGE_BYTES, "freellm_vision_image_invalid");
  return withTimeout(VISION_TIMEOUT_MS, async signal => {
    const response = await fetchImpl(`${base}/chat/completions`, {method: "POST", signal,
      headers: {"Authorization": authorization, "Content-Type": "application/json"},
      body: JSON.stringify({model: "auto", max_tokens: 400, temperature: 0.3, messages: [{role: "user", content: [
        {type: "text", text: instruction},
        {type: "image_url", image_url: {url: `data:${type};base64,${buffer.toString("base64")}`}},
      ]}]})});
    if (!response.ok) {
      await response.body?.cancel();
      throw new Error(`freellm_vision_http_${response.status}`);
    }
    const json = await response.json();
    const text = json?.choices?.[0]?.message?.content;
    if (typeof text !== "string" || !text.trim()) throw new Error("freellm_vision_empty_response");
    return text.replace(/<think>[\s\S]*?<\/think>/gi, "").trim();
  });
}

async function transcribeAudioFreeLlm({baseUrl, apiKey, audioBase64, mimeType, language = "de", fetchImpl = fetch}) {
  const {base, authorization} = credentials(baseUrl, apiKey, "freellm_audio");
  const extension = AUDIO_TYPES.get(mimeType);
  if (!extension) throw new Error("freellm_audio_type_invalid");
  const buffer = decodedMedia(audioBase64, MAX_AUDIO_BYTES, "freellm_audio_invalid");
  let lastError = "freellm_audio_unavailable";
  for (const model of TRANSCRIPTION_MODELS) {
    const form = new FormData();
    form.append("file", new Blob([buffer], {type: mimeType}), `memo.${extension}`);
    form.append("model", model);
    form.append("language", language);
    form.append("response_format", "json");
    const result = await withTimeout(AUDIO_TIMEOUT_MS, async signal => {
      const response = await fetchImpl(`${base}/audio/transcriptions`, {method: "POST", signal,
        headers: {"Authorization": authorization}, body: form});
      if (!response.ok) {
        await response.body?.cancel();
        return {error: `freellm_audio_http_${response.status}`, retry: response.status === 400 || response.status === 404};
      }
      const json = await response.json();
      const text = typeof json?.text === "string" ? json.text.trim() : "";
      return text ? {text} : {error: "freellm_audio_empty_response", retry: false};
    });
    if (result.text) return result.text;
    lastError = result.error;
    if (!result.retry) break;
  }
  throw new Error(lastError);
}

module.exports = {describeImageFreeLlm, transcribeAudioFreeLlm, MAX_IMAGE_BYTES, MAX_AUDIO_BYTES, AUDIO_TYPES, IMAGE_TYPES};
