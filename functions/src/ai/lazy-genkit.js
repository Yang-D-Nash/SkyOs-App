"use strict";

// Loaded on first use only (Audit 04.12.): genkit plus the Vertex plugin cost several hundred ms and ~76 MB on
// every cold start of all ~84 functions, yet only the paid fallback paths (visual without gateway, agent flow)
// use them. Memoized per instance.
let instance = null;

function lazyGenkit() {
  if (!instance) {
    const {genkit} = require("genkit");
    const {vertexAI} = require("@genkit-ai/google-genai");
    instance = {
      vertexAI,
      ai: genkit({
        plugins: [vertexAI({location: "us-central1"})],
        model: vertexAI.model("gemini-2.5-flash-lite"),
      }),
    };
  }
  return instance;
}

module.exports = {lazyGenkit};
