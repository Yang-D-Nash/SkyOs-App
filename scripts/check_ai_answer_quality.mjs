// Source contract for AI answer quality, Markdown answers and the in-chat privacy hint (Owner 04.12.2026).
// Static only: no model call, no app run, no visual or runtime acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createRequire} from 'node:module';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const require = createRequire(import.meta.url);
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';

const qualitySource = read('functions/src/ai/text-quality.js');
assert(!/require\(/.test(qualitySource), 'Answer-quality rules stay pure');
const quality = require('../functions/src/ai/text-quality.js');
assert(quality.CHAT_ANSWER_TOKENS.standard >= 4096, 'Standard answers are not cut to a few hundred tokens');
assert(quality.CHAT_ANSWER_TOKENS.ceiling >= quality.CHAT_ANSWER_TOKENS.detailed);
const messages = quality.composeChatMessages({instruction: 'Marke', modeHint: 'Modus', prompt: 'Hallo',
  now: new Date('2026-12-04T12:00:00Z')});
assert.equal(messages[0].role, 'system');
assert.equal(messages[1].content, 'Hallo', 'The user request stays the user message unchanged');
assert(messages[0].content.includes('Dezember 2026'), 'The assistant knows today\'s date');
assert(/Sprache des Nutzers/.test(quality.CORE_ASSISTANT_INSTRUCTION), 'Answers follow the user\'s language');
assert(/Passwörter/.test(quality.CORE_ASSISTANT_INSTRUCTION), 'The assistant never asks for secrets');

const index = read('functions/index.js');
assert(index.includes('composeChatMessages({') && index.includes('messages: requestMessages'),
  'Chat requests use a real system message');
assert(!index.includes('function composeTextGenerationPrompt('), 'No runtime debug lines in the chat prompt');
assert(/exports\.generateAiText = onCall\(\{[\s\S]{0,160}timeoutSeconds: 180/.test(index),
  'Long streamed answers have time to finish');
assert(index.includes('Math.max(botRuntime.costGuard.standardAnswerMaxOutputTokens, CHAT_ANSWER_TOKENS.standard)'),
  'Saved smaller runtime values do not cut answers below the quality floor');
const transport = read('functions/src/security/freellmapi-text-transport.js');
assert(transport.includes('totalTimeoutMs') && transport.includes('const MAX_OUTPUT_TOKENS = 1024;'),
  'Gateway keeps its 1024 default; only explicit callers get more');

// Co-Writer: same full length, bounded by its 180 s function and app timeouts.
const cowriter = require('../functions/src/songwriting/cowriter-handler.js');
assert.equal(cowriter.OUTPUT_TOKENS, 4096, 'Co-Writer answers get the full 4096 tokens');
assert(cowriter.GENERATION_DEADLINE_MS < 180_000 && cowriter.ATTEMPT_MAX_MS <= cowriter.GENERATION_DEADLINE_MS,
  'Co-Writer attempts finish inside the 180 s function timeout');
assert(index.includes('totalTimeoutMs: timeoutMs}'), 'Co-Writer passes its per-attempt time budget to the gateway');
assert(/exports\.songwritingCoWriter = onCall\(\{[\s\S]{0,120}timeoutSeconds: 180/.test(index));

// Markdown answers on both apps, user messages stay plain text.
assert(read(`${ios}Views/AI/AIView.swift`).includes('AIMarkdownText(text: message.text'));
assert(read(`${android}ui/screen/AiScreen.kt`).includes('AiMarkdownText(message.text'));
const iosMarkdown = read(`${ios}Views/AI/AIMarkdownText.swift`);
const androidMarkdown = read(`${android}ui/component/AiMarkdownText.kt`);
assert(iosMarkdown.includes('scheme?.lowercased() == "https"') && androidMarkdown.includes('(https://'),
  'Only https links are tappable');
for (const source of [iosMarkdown, androidMarkdown]) {
  assert(/Code kopieren/.test(source), 'Code blocks can be copied');
}

// Privacy hint under the composer on both apps; detection stays on the device.
assert(read(`${ios}Views/AI/AIView.swift`).includes('AIPrivacyHintLine(draft: viewModel.draft'));
assert(read(`${android}ui/screen/AiScreen.kt`).includes('AiPrivacyHintLine('));
const iosHint = read(`${ios}Services/AI/AISensitiveDataHint.swift`);
const androidHint = read(`${android}data/AiSensitiveDataHint.kt`);
for (const source of [iosHint, androidHint]) {
  assert(!/httpsCallable|URLSession|Firebase|fetch\(/.test(source), 'Sensitive-data detection never leaves the device');
  assert(/luhn/i.test(source) && /passwort/.test(source), 'Cards (Luhn) and passwords are recognised');
}
for (const key of ['ai.privacy.hint.default', 'ai.privacy.info.title']) {
  assert(read(`${ios}de.lproj/Localizable.strings`).includes(`"${key}"`) && read(`${ios}en.lproj/Localizable.strings`).includes(`"${key}"`));
}
for (const folder of ['values', 'values-de']) {
  assert(read(`androidApp/src/main/res/${folder}/strings.xml`).includes('name="ai_privacy_hint_default"'));
}

console.log('AI answer quality: pure rules, system message, 4096-token answers, 180 s streaming, Co-Writer 4096 tokens, Markdown on both apps, ' +
  'on-device privacy hint. Not a model evaluation, runtime or visual acceptance.');
