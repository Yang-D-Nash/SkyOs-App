#!/usr/bin/env node
// Source inspection only; no provider requests, app execution or functional tests.
import {readFileSync} from "node:fs";
const read = (relative) => readFileSync(new URL(`../${relative}`, import.meta.url), "utf8");
const violations = [];
for (const relative of [
  "Skydown App/Services/AI/AIChatServicing.swift",
  "androidApp/src/main/java/com/nash/skyos/data/AiChatClient.kt",
]) {
  const source = read(relative);
  if (/FirebaseAI|com\.google\.firebase\.ai|GenerativeModel|generateContentStream|spark_direct_text/.test(source)) {
    violations.push(`${relative}: default text service must not bypass server authorization with a direct-provider path.`);
  }
  if (!/ServerStreamingAITextService|ServerStreamingAiTextClient/.test(source)) {
    violations.push(`${relative}: default server streaming delegation is missing.`);
  }
}
const backend = read("functions/index.js");
const start = backend.indexOf("exports.generateAiText =");
const end = backend.indexOf("exports.generateAiVisual =", start);
if (start < 0 || end < start || !backend.slice(start, end).includes("runAuthorizedAiText")) {
  violations.push("generateAiText must retain the authorize-before-generate boundary.");
}
if (violations.length) {
  console.error(violations.join("\n"));
  process.exitCode = 1;
} else {
  console.log("AI routing boundaries OK (static only; not a cost guarantee or security/functional test).");
}
