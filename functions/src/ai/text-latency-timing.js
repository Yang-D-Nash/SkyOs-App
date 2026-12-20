"use strict";

const {performance} = require("node:perf_hooks");

const STAGES = ["security", "workspace", "admission", "context", "gateway", "first_chunk", "complete"];
const OUTCOMES = new Set(["completed", "blocked", "retryable", "failed", "cancelled"]);

function writeLocalTiming(summary) {
  console.info("GodaiBackendTiming", JSON.stringify(summary));
}

function readClock(now) {
  try {
    const time = now();
    return Number.isFinite(time) ? time : null;
  } catch {
    return null;
  }
}

/**
 * Opt-in Firebase emulator diagnostics only. Stage values are elapsed milliseconds
 * from timer start, not per-stage durations. A stage is recorded once at most.
 */
function startAiTextLatencyTiming({
  env = process.env,
  now = () => performance.now(),
  write = writeLocalTiming,
} = {}) {
  if (env.FUNCTIONS_EMULATOR !== "true" || env.GODAI_LOCAL_TIMING !== "1" ||
      env.K_SERVICE || env.K_REVISION || process.env.K_SERVICE || process.env.K_REVISION) return null;

  const started = readClock(now);
  if (started === null) return null;
  const marks = new Map();
  let finished = false;
  const elapsed = () => {
    const current = readClock(now);
    if (current === null) return null;
    const duration = current - started;
    return Number.isFinite(duration) && duration >= 0 ? Math.round(duration) : null;
  };

  return {
    mark(stage) {
      if (finished || !STAGES.includes(stage) || marks.has(stage)) return;
      marks.set(stage, elapsed());
    },
    finish(outcome) {
      if (finished) return;
      finished = true;
      const summary = {
        scope: "callable_emulator",
        security_ms: marks.get("security") ?? null,
        workspace_ms: marks.get("workspace") ?? null,
        admission_ms: marks.get("admission") ?? null,
        context_ms: marks.get("context") ?? null,
        gateway_ms: marks.get("gateway") ?? null,
        first_chunk_ms: marks.get("first_chunk") ?? null,
        complete_ms: marks.get("complete") ?? null,
        total_ms: elapsed(),
        outcome: OUTCOMES.has(outcome) ? outcome : "failed",
      };
      try {
        // Never block the callable or propagate a diagnostics-only writer failure.
        void Promise.resolve(write(summary)).catch(() => {});
      } catch {
        // The logger is not part of request completion.
      }
    },
  };
}

function withLocalAiTextTiming(handler, options) {
  return function (request, response) {
    const timing = startAiTextLatencyTiming(options);
    if (!timing) return handler.call(this, request, response, null);
    return (async () => {
      try {
        const result = await handler.call(this, request, response, timing);
        timing.mark("complete");
        timing.finish("completed");
        return result;
      } catch (error) {
        timing.finish(response?.signal?.aborted === true ? "cancelled" : "failed");
        throw error;
      }
    })();
  };
}

module.exports = {startAiTextLatencyTiming, withLocalAiTextTiming};
