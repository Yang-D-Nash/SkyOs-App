// Source contract for Skydown credits (Owner 04.12.2026). Static only: no Firestore, no app run, no billing proof.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createRequire} from 'node:module';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const require = createRequire(import.meta.url);
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';

const creditsSource = read('functions/src/ai/credits.js');
assert(!/require\((?!["']\.)/.test(creditsSource), 'Credit rules stay pure: no SDK or network modules');
const credits = require('../functions/src/ai/credits.js');
assert.equal(credits.CREDIT_COSTS.chat, 0, 'Plain chat questions cost no credits (fair use instead)');
assert.equal(credits.CREDIT_COSTS.cowriterLight, 5);
assert.equal(credits.CREDIT_COSTS.cowriterHeavy, 10);
assert.equal(credits.CREDIT_COSTS.image, 10);
assert.equal(credits.creditAllowanceFor({plan: 'free'}).period, 'day', 'Free credits refill daily');
for (const plan of ['creator', 'studio']) {
  assert.equal(credits.creditAllowanceFor({plan}).period, 'month', `${plan} has a monthly pool`);
}
assert(credits.isCreditUnlimitedPlan('owner_unlimited') && credits.isCreditUnlimitedPlan('internal_team'),
  'Owner and crew (admin → internal_team) have no credit cap');
assert(!credits.isCreditUnlimitedPlan('studio') && !credits.isCreditUnlimitedPlan('free'));
assert.equal(credits.creditAllowanceFor({plan: 'creator', override: 10}).credits, 1500, 'Per-user override only raises');
assert.equal(credits.admitCredits({used: 45, cost: 10, limit: 50}).allowed, false);

const index = read('functions/index.js');
assert(index.includes('creditsEnabled: true,') && index.includes('creditsEnabled: data.creditsEnabled !== false'),
  'Credits default on, switchable off via adminConfig/aiRuntime without a deploy');
assert(index.includes('denyReasonInTransaction = "credits_exhausted"') && index.includes('denyReasonInTransaction = "fair_use_reached"'),
  'Credit and fair-use denials are booked inside the quota transaction');
assert(index.includes('users/${auth.uid}/aiCredits/${monthKey}') && index.includes('creditPoolRef ? transaction.get(creditPoolRef)'),
  'Monthly pool is read and written in the same transaction');
assert(!read('firestore.rules').includes('aiCredits'), 'Credit pools stay server-only (no client rule)');
assert(index.includes('creditCost: coWriterCreditCost(input)'), 'Co-Writer prices its request on the server');

const handler = read('functions/src/songwriting/cowriter-handler.js');
assert(handler.includes('CREDIT_COSTS.cowriterHeavy') && handler.includes('CREDIT_COSTS.cowriterLight'));
assert(read(ios + 'ViewModels/AI/SongwritingCoWriterViewModel.swift').includes('!media.isEmpty ? 10 : 5'),
  'iOS cost hint mirrors the server price');
assert(read(android + 'ui/viewmodel/SongwritingCoWriterViewModel.kt').includes('media.isNotEmpty()) 10 else 5'),
  'Android cost hint mirrors the server price');
for (const [file, marker] of [[ios + 'Services/AI/AIChatServicing.swift', 'payload["creditPeriod"]'],
  [ios + 'Services/AI/AgentServicing.swift', 'payload["creditPeriod"]'],
  [android + 'data/AiUsageSnapshot.kt', 'usage["creditPeriod"]']]) {
  assert(read(file).includes(marker), `Usage parser must read the credit period: ${file}`);
}
console.log('AI credits: pure rules, chat free with fair use, day/month pools, crew unlimited, server-priced Co-Writer, apps parse unit and period. Not billing, runtime or visual acceptance.');
