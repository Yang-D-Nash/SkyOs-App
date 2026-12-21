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
const contracts = read("Skydown App/Models/AI/AIConversationHistoryReading.swift");
const window = read("Skydown App/ViewModels/AI/AIConversationHistoryWindow.swift");
const reader = read("Skydown App/Services/AI/FirestoreAIConversationHistoryReader.swift");
const maintenance = read("Skydown App/Services/AI/AIConversationSyncService.swift");
for (const [file, limit] of [
  ["Skydown App/Models/AI/AIConversationHistoryReading.swift", 100],
  ["Skydown App/ViewModels/AI/AIConversationHistoryWindow.swift", 210],
  ["Skydown App/Services/AI/FirestoreAIConversationHistoryReader.swift", 160],
  ["Skydown App/Services/AI/AIConversationHistoryCodec.swift", 200],
  ["Skydown App/Services/AI/AIConversationSyncService.swift", 220],
  ["Skydown App/Services/AI/AIHistoryMaintenanceGate.swift", 60],
]) {
  if (read(file).split("\n").length > limit) violations.push(`${file}: keep AI history responsibilities focused.`);
}
if (/import Firebase|\b(Firestore|Functions|URLSession)\s*\./.test(contracts + window)) {
  violations.push("AI history: contracts and window state must not construct infrastructure SDKs.");
}
if (!reader.includes('.whereField("source", isEqualTo: source.rawValue)') ||
    !reader.includes('.order(by: FieldPath.documentID(), descending: true)') ||
    !reader.includes('.limit(to: max(1, min(slice.limit, sessions ? 12 : 60)))') ||
    !reader.includes('query.start(after: [Timestamp(seconds: cursor.seconds, nanoseconds: cursor.nanoseconds), cursor.documentID])') ||
    !reader.includes('getDocuments(source: .server)') || !reader.includes('Auth.auth().currentUser?.uid == userID')) {
  violations.push("AI history: retain bounded source-first, account-bound, stable nanosecond cursor/server-page reads.");
}
if (/\.(setData|updateData|deleteDocument|commit)\(/.test(reader) ||
    !window.includes('self.generation == identity') || !window.includes('threadGeneration == selection') ||
    !window.includes('!page.isFromCache && !self.seeded') || !window.includes('sessionReads < 40') ||
    !window.includes('entryReads < 360') || !window.includes('threadReads < 360')) {
  violations.push("AI history: partial reads cannot mutate data; preserve account/selection isolation and bounded manual windows.");
}
for (const file of ["AIChatViewModel", "AgentChatViewModel"]) {
  const source = read(`Skydown App/ViewModels/AI/${file}.swift`);
  if (/syncService\.(fetchSnapshot|fetchMaintenanceSnapshot|observeSnapshot)\(/.test(source) ||
      !source.includes('historyStore.mergeRemotePage(') || !source.includes('historyWindow.activate(')) {
    violations.push(`${file}: presentation must use partial-page merge, never maintenance/full-snapshot replacement.`);
  }
}
const local = read("Skydown App/Services/AI/AIScriptHistoryStore.swift");
if (!local.includes('func mergeRemotePage(') || !local.includes('private func replaceRemoteState(') ||
    !maintenance.includes('private func fetchMaintenanceSnapshot(') || maintenance.includes('addSnapshotListener')) {
  violations.push("AI history: separate presentation-page merge from complete maintenance/lifecycle operations.");
}
if (!maintenance.includes('maintenanceGate.begin(') || !maintenance.includes('maintenanceGate.finish(') ||
    !read("Skydown App/Services/AI/AIHistoryMaintenanceGate.swift").includes('15 * 60')) {
  violations.push("AI history: repeated saves must not re-trigger complete maintenance scans in parallel/every turn.");
}
const indexes = JSON.parse(read("firestore.indexes.json")).indexes;
for (const [collection, field, sessionScoped] of [["aiSessions", "updatedAt", false], ["aiEntries", "createdAt", false], ["aiEntries", "createdAt", true]]) {
  if (!indexes.some(i => i.collectionGroup === collection && i.queryScope === "COLLECTION" &&
      i.fields.some(f => f.fieldPath === "source") && i.fields.some(f => f.fieldPath === field && f.order === "DESCENDING") &&
      i.fields.some(f => f.fieldPath === "sessionId") === sessionScoped)) {
    violations.push(`AI history: missing source/time${sessionScoped ? '/session' : ''} index for ${collection}.`);
  }
}
const start = backend.indexOf("exports.generateAiText =");
const end = backend.indexOf("exports.generateAiVisual =", start);
const textCallable = read("functions/src/ai/text-callable.js");
const textStream = read("functions/src/security/ai-text-stream.js");
const authorize = textStream.indexOf("const usage = await authorize()");
const generate = textStream.indexOf("await generate(usage)");
if (start < 0 || end < start || !backend.slice(start, end).includes("createAiTextCallableHandler({") ||
    !textCallable.includes("await runAuthorizedAiText({") ||
    !textCallable.includes("authorize: () => authorizeAiUsage({") ||
    !textCallable.includes("return generateAiTextReply({") || authorize < 0 || generate <= authorize) {
  violations.push("generateAiText must retain the authorize-before-generate boundary.");
}
if (violations.length) {
  console.error(violations.join("\n"));
  process.exitCode = 1;
} else {
  console.log("AI routing boundaries OK (static only; not a cost guarantee or security/functional test).");
}
