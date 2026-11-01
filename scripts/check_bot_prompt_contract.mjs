// Static source inspection only, not a model evaluation or jailbreak/security test.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const source = read('functions/index.js');
for (const [start, end] of [
  ['const DEFAULT_AI_TEXT_INSTRUCTION', 'const DEFAULT_AI_VISUAL_INSTRUCTION'],
  ['const DEFAULT_AI_VISUAL_INSTRUCTION', 'const DEFAULT_AI_FAQ_INSTRUCTION'],
  ['const DEFAULT_AI_FAQ_INSTRUCTION', 'const AI_VISUAL_PHOTOGRAPHY_DIRECTION'],
  ['const DEFAULT_AGENT_SYSTEM_PROMPT', 'const DEFAULT_AI_FAQ_KNOWLEDGE_BASE'],
]) {
  const block = source.slice(source.indexOf(start), source.indexOf(end));
  assert(block.includes('${BOT_PROMPT_POLICY.reliability}'), `Shared policy missing: ${start}`);
}
const policy = read('functions/src/help/bot-prompt-policy.js');
assert(policy.includes('const reliability = `${quality}'), 'Quality guidance must reach existing default consumers');
assert(!/require\(|httpsCallable|fetch\(/.test(policy), 'Prompt policy is text only, not an execution layer');
console.log('Bot default prompt wiring OK. Saved overrides and actual model behavior are not validated.');
