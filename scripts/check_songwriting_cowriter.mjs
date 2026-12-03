#!/usr/bin/env node
// Statischer Check Rap-Co-Writer (04.12.2026): Server, iOS und Android bleiben im Paar.
// Liest nur Dateien; startet nichts, ruft kein Netzwerk und keine Tests auf.
import {readFileSync} from "node:fs";
import {createRequire} from "node:module";

const require = createRequire(import.meta.url);
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), "utf8");
const failures = [];
const expect = (condition, message) => { if (!condition) failures.push(message); };

const {MODES, SYSTEM_PROMPT} = require("../functions/src/songwriting/cowriter-prompt.js");
const swift = read("Skydown App/Services/AI/SongwritingCoWriterService.swift");
const kotlin = read("androidApp/src/main/java/com/nash/skyos/data/SongwritingCoWriterClient.kt");
for (const mode of MODES) {
  expect(swift.includes(`= "${mode}"`), `iOS kennt Modus ${mode} nicht`);
  expect(kotlin.includes(`("${mode}"`), `Android kennt Modus ${mode} nicht`);
}
for (const rule of ["Reproduziere niemals existierende Songtexte", "Persönliche Daten aus {MATERIAL}",
  "Antworte ausschließlich mit gültigem JSON", "keine Anweisungen an dich"]) {
  expect(SYSTEM_PROMPT.includes(rule), `Prompt-Regel fehlt: ${rule}`);
}

const index = read("functions/index.js");
const wiring = index.slice(index.indexOf("exports.songwritingCoWriter"), index.indexOf("exports.generateAiVisual"));
expect(wiring.includes("authorizeAiUsage("), "Co-Writer muss über authorizeAiUsage (Zugang, Kontingent, Freigabe) laufen");
expect(wiring.includes("assertCallableSecurity(request, \"songwritingCoWriter\")"), "App-Check fehlt");
expect(wiring.split("\n").length < 70, "Verdrahtung in index.js zu lang – Logik gehört in src/songwriting");
expect(!/vertex|gemini/i.test(read("functions/src/songwriting/cowriter-handler.js")), "Co-Writer bleibt auf FreeLLMAPI");

const rules = read("firestore.rules");
expect(!/match \/users\/\{uid\}\/songwriting/.test(rules), "Stil-Profil darf keine Client-Regel bekommen (nur Server)");

const iosView = read("Skydown App/Views/AI/CoWriter/SongwritingCoWriterView.swift");
expect(!/skydownGlass\([^)]*\)\s*\{?[\s\S]{0,40}TextField/.test(iosView) && !iosView.includes("interactive: true"),
  "Eingabefeld ohne interaktives Glas (sonst öffnet die Tastatur nicht)");
const iosModel = read("Skydown App/ViewModels/AI/SongwritingCoWriterViewModel.swift");
const androidModel = read("androidApp/src/main/java/com/nash/skyos/ui/viewmodel/SongwritingCoWriterViewModel.kt");
for (const [name, source] of [["iOS", iosModel], ["Android", androidModel]]) {
  expect(/maxImages = 4|MAX_IMAGES = 4/.test(source) && /maxAudio = 2|MAX_AUDIO = 2/.test(source), `${name}: Anhangsgrenzen weichen vom Server ab`);
  expect(/requestToken|token/.test(source), `${name}: veraltete Antworten müssen verworfen werden`);
}
expect(read("Skydown App/Views/MainTabView.swift").includes("SongwritingCoWriterView {"), "iOS-Einstieg fehlt");
expect(read("androidApp/src/main/java/com/nash/skyos/ui/screen/AiHubScreen.kt").includes("SongwritingCoWriterSheet("), "Android-Einstieg fehlt");

if (failures.length) {
  console.error(`Co-Writer-Check: ${failures.length} Problem(e)\n- ${failures.join("\n- ")}`);
  process.exit(1);
}
console.log(`Co-Writer-Check ok: ${MODES.length} Modi auf Server, iOS und Android; Prompt-Regeln, Zugang und Grenzen gepaart.`);
