#!/usr/bin/env node
// KI-Seite als ein Chat (Phase 9): gepaarter, deterministischer Absichts-Router. Nur Quelltext-Nachweis.
import { readFileSync } from 'node:fs';
const root = new URL('../', import.meta.url);
const read = path => readFileSync(new URL(path, root), 'utf8');
const swift = read('Skydown App/Services/AI/AIIntentRouter.swift');
const kotlin = read('androidApp/src/main/java/com/nash/skyos/ui/model/AiIntentRouter.kt');
const assert = (ok, message) => { if (!ok) { console.error(message); process.exit(1); } };
const cues = (source, name) => {
  const match = source.match(new RegExp(`${name}\\s*=\\s*(?:listOf\\()?\\[?([\\s\\S]*?)[\\])]`));
  return match ? [...match[1].matchAll(/"([^"]+)"/g)].map(m => m[1]) : [];
};
for (const name of ['imageCues', 'reminderCues', 'taskCues', 'noteCues', 'briefingCues']) {
  const a = cues(swift, name), b = cues(kotlin, name);
  assert(a.length > 0 && JSON.stringify(a) === JSON.stringify(b), `Router cues must match on both platforms: ${name}`);
}
for (const source of [swift, kotlin]) {
  assert(/allowsAgent/.test(source), 'Agent intents require agent access');
  assert(!/URLSession|httpsCallable|Firebase|import android\.|import androidx\./.test(source), 'Router stays pure: no network or UI');
  assert(source.split('\n').length <= 60, 'Router stays focused');
}
// Owner check precedes agent cues; image cues are evaluated for everyone.
assert(swift.indexOf('if allowsAgent') < swift.indexOf('reminderCues.contains') &&
  kotlin.indexOf('if (allowsAgent)') < kotlin.indexOf('reminderCues.any'), 'Agent cues only inside the agent-access branch');
// Ein Chat: Hub ohne Modus-Leiste, Composer routet, Agent-Entwurf wird übergeben statt still ausgeführt.
const iosHub = read('Skydown App/Views/MainTabView.swift');
const iosChat = read('Skydown App/Views/AI/AIView.swift');
const androidHub = read('androidApp/src/main/java/com/nash/skyos/ui/screen/AiHubScreen.kt');
const androidChat = read('androidApp/src/main/java/com/nash/skyos/ui/screen/AiScreen.kt');
assert(!iosHub.includes('AIHubCompactHeader(\n') && !/^\s+AiHubCompactHeader\(\s*$/m.test(androidHub), 'AI hub shows one chat without the mode strip');
assert(iosHub.includes('onAgentPrompt:') && androidHub.includes('onAgentPrompt ='), 'Hub hands agent drafts to the agent surface');
assert(iosChat.includes('AIIntentRouter.intent(') && iosChat.includes('AIIntentChip(') && iosChat.includes('onSend: sendRouted'), 'iOS composer routes through the intent router');
assert(androidChat.includes('AiIntentRouter.intent(') && androidChat.includes('AiIntentChip(') && androidChat.includes('viewModel.generateVisual(uiState.draft)'), 'Android composer routes through the intent router');
assert(iosHub.includes('AIHubAgentPanel(') && iosHub.includes('showsAgentPanel = true') && androidHub.includes('AiHubAgentPanel(') && androidHub.includes('showsAgentPanel = true'), 'Agent opens as a panel over the chat with a way back');
assert(iosHub.includes('showsCartShortcut: false') && androidHub.includes('showsCartShortcut = false'), 'AI keeps the cart in the overflow menu on both platforms');
const androidActions = read('androidApp/src/main/java/com/nash/skyos/ui/component/AppTopBarSessionActions.kt');
assert(iosHub.includes('useMiniMode || !showsCartShortcut') && androidActions.includes('balancedMiniMode || !showsCartShortcut'), 'Overflow navigation remains reachable at regular widths when the cart shortcut is hidden');
for (const language of ['de', 'en', 'es', 'fr', 'it', 'ja', 'nl', 'pl', 'pt', 'tr']) {
  assert(read(`Skydown App/${language}.lproj/Localizable.strings`).includes('"ai.history.delete_error" = "') &&
    read(`androidApp/src/main/res/values${language === 'en' ? '' : `-${language}`}/strings.xml`).includes('<string name="ai_history_delete_error">'),
    `History deletion feedback must be localized on both platforms: ${language}`);
}
console.log('AI unified chat: paired deterministic intent router, access-gated agent intents. Source evidence only.');
