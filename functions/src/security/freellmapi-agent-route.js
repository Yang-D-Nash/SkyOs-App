"use strict";

// Agent replies over the self-hosted FreeLLMAPI gateway (owner decision 2026-12-03: free, no paid fallback).
// Takes the already-built system/history/user messages, keeps them inside the gateway's context budget by
// dropping the oldest history turns first, and retries once because the gateway picks a provider per call.
const {generateFreeLlmText, MAX_MESSAGES_BYTES, isPermanentFreeLlmError} = require("./freellmapi-text-transport");

const AGENT_TEMPERATURE = 0.65;
const AGENT_MAX_OUTPUT_TOKENS = 1024;
const MAX_ATTEMPTS = 2;

function fitAgentMessages({system, messages}) {
  const turns = Array.isArray(messages) ? messages.filter(m => typeof m?.content === "string" && m.content.trim()) : [];
  const head = typeof system === "string" && system.trim() ? [{role: "system", content: system.trim()}] : [];
  const size = list => list.reduce((sum, m) => sum + Buffer.byteLength(m.content, "utf8"), 0);
  // The last turn is the current user prompt; never drop it.
  while (turns.length > 1 && size([...head, ...turns]) > MAX_MESSAGES_BYTES) turns.shift();
  return [...head, ...turns];
}

async function runFreeLlmAgent({baseUrl, apiKey, chat, logger, model = "auto", user = "", unlimited = false,
  generate = generateFreeLlmText}) {
  const messages = fitAgentMessages(chat);
  let lastReason = "unknown";
  for (let attempt = 1; attempt <= MAX_ATTEMPTS; attempt += 1) {
    try {
      return await generate({baseUrl, apiKey, messages, model, user, unlimited,
        maxOutputTokens: AGENT_MAX_OUTPUT_TOKENS, temperature: AGENT_TEMPERATURE});
    } catch (error) {
      lastReason = error instanceof Error ? error.message : "unknown";
      logger?.warn?.("FreeLLMAPI agent route failed.", {attempt, reason: lastReason});
      if (lastReason === "freellm_text_context_limit") break;
      // Gateway limits/lock: retrying cannot help and must not count twice.
      if (isPermanentFreeLlmError(error) && (error.message.startsWith("ai_gateway_") || error.viaGateway)) {
        error.reason = lastReason;
        throw error;
      }
    }
  }
  const failure = new Error("freellm_agent_unavailable");
  failure.reason = lastReason;
  throw failure;
}

module.exports = {runFreeLlmAgent, fitAgentMessages};
