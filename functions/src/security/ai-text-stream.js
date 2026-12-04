"use strict";

async function streamAiText({generateStream, request, onChunk}) {
  const generation = generateStream(request);
  // Observe early rejection even while the chunk iterator is still running.
  const completion = Promise.resolve(generation.response);
  completion.catch(() => {});
  for await (const chunk of generation.stream) {
    if (typeof chunk.text === "string" && chunk.text.length > 0) {
      await onChunk({delta: chunk.text});
    }
  }
  const response = await completion;
  if (typeof response.text !== "string" || !response.text.trim()) {
    throw new Error("AI stream completed without final text");
  }
  return response.text.trim();
}

// This boundary must complete authorization/reservation before any generator runs.
// `refund` (optional) runs when generation fails, so a failed request does not count twice on retry.
async function runAuthorizedAiText({authorize, generate, refund}) {
  const usage = await authorize();
  try {
    const result = await generate(usage);
    return {usage, result};
  } catch (error) {
    if (refund) await Promise.resolve().then(() => refund(usage, error)).catch(() => {});
    throw error;
  }
}

async function deliverAiTextChunk(response, chunk) {
  if (response.signal?.aborted) throw new Error("AI stream client disconnected");
  await response.sendChunk(chunk);
  if (response.signal?.aborted) throw new Error("AI stream client disconnected");
  // sendChunk=false can also mean transport backpressure, not just disconnect.
}

module.exports = {streamAiText, runAuthorizedAiText, deliverAiTextChunk};
