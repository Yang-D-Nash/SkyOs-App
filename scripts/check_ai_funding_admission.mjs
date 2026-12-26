// Static composition and boundary evidence, not receipt authenticity or runtime acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import textRoute from '../functions/src/security/vertex-text-route.js';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
for (const name of ['ai-funding-admission', 'paid-ai-funding-policy', 'paid-ai-funding-recorder']) {
  const s = read(`functions/src/security/${name}.js`);
  assert(s.trimEnd().split('\n').length <= 150, `${name}: focused module budget`);
  assert(!/require\(["'](?:firebase|google-auth)|\bfetch\(/.test(s), `${name}: injected IO only`);
}
const root = read('functions/index.js');
const text = read('functions/src/ai/text-callable.js');
const textCallable = root.slice(root.indexOf('exports.generateAiText ='), root.indexOf('const aiWorkspaceStore ='));
assert(textCallable.includes('createAiTextCallableHandler({') &&
  textCallable.includes('textRouteReservation: TEXT_ROUTE_RESERVATION,'),
  'deployed callable uses the checked text handler and injects the configured Vertex reservation');
assert(![root, text].some(source => /\bawait\s+reserveTextRoute\s*\(/.test(source)),
  'no second independent text reservation after quota commit');
assert(root.includes('prepareAiFundingAdmission({transaction,firestore:admin.firestore()'));
assert(root.includes('fundingEnabled:process.env.AI_REVENUE_FUNDING_ENABLED === "true"'));
assert(root.includes('paidPolicyEnabled:process.env.AI_PAID_POLICY_V1_ENABLED === "true"'));
// Vertex text is bounded even in legacy mode. The server-selected free gateway skips only monetary reservation.
const authorizeText = text.split('authorize: () => authorizeAiUsage({')[1]?.split('generate: (usage) =>')[0] ?? '';
assert(authorizeText.includes('provider: "google_vertex",') && authorizeText.includes('model: selectedModel,') &&
  authorizeText.includes('estimateCurrency: "EUR",') && authorizeText.includes('boundedTextRoute: !useFreeLlm,') &&
  authorizeText.includes('estimatedCostMicros: useFreeLlm ? 0 : constants.textRouteReservation,') &&
  authorizeText.includes('zeroCostRoute: useFreeLlm,'),
  'Vertex text keeps bounded EUR reservation; only the free gateway is exempt');
assert.match(text, /const useFreeLlm = Boolean\(freeAiRoute\("chat"\)\);\s*if \(!useFreeLlm && !paidAiFallbackAllowed\(\)\) \{\s*throw new HttpsError/);
const execution = read('functions/src/security/ai-text-stream.js');
assert.match(execution, /async function runAuthorizedAiText[^\n]*\n\s*const usage = await authorize\(\);\s*try \{\s*const result = await generate\(usage\);/,
  'generation must wait for successful authorization and reservation');
// Agent (owner decision 2026-12-03): zero reservation only on the FreeLLMAPI route; Grok/Gemini keep their estimate.
assert(root.includes('estimatedCostMicros: freeLlmAgentActive ? 0 : (agentInput.executeAutomation ? 260_000 : 110_000),'),
  'paid agent routes keep their cost estimate; only the free gateway is exempt');
assert.match(root, /paidBudget\.commit\(\);\s*transaction\.set\(usageRef, \{/,
  'prepared reservation and quota usage are written in the same transaction');
assert(root.includes('if (!paidBudget.revenueFunded && !isZeroCostRoute) transaction.set(burnGuardRef, {'));
// Free gateway (audit 04.12.): zero is booked only on a server-decided route flag, never from a client estimate.
assert(root.includes('const normalizedEstimatedCostMicros = isZeroCostRoute ? 0 : resolveEstimatedCostMicros({'),
  'only the server-side zero-cost flag bypasses the minimum-price floor');
assert(![root, text].some(source => /zeroCostRoute:\s*(?:request|input|agentInput)\b/.test(source)),
  'zeroCostRoute must not come from client input');
for (const flag of ['zeroCostRoute: freeLlmActive,', 'zeroCostRoute: freeLlmAgentActive,', 'zeroCostRoute: true,'])
  assert(root.includes(flag), `free route passes ${flag}`);
const admission = read('functions/src/security/ai-funding-admission.js');
assert(admission.includes('role !== expectedRole') && admission.includes('paid_entitlement_changed'));
assert(admission.includes('pool === "paid" && !paidPolicyEnabled') && admission.includes('requireFunding: pool === "paid"'));
assert.match(admission, /if \(boundedTextRoute && pool !== "paid"\) \{[\s\S]*?operator = await prepareTextRouteReservation\(\{transaction,/,
  'bounded non-revenue text uses the shared operator reservation; paid funding uses its own ledger');
assert(admission.includes('transaction.create(admissionRef,') && admission.includes('paid.commit(); operator?.commit();'));
const recorder = read('functions/src/security/paid-ai-funding-recorder.js');
assert(recorder.includes('tx.create(claimRef,') && recorder.includes('tx.create(ref,'));
assert(recorder.includes('funding_claim_conflict_or_missing_state') && recorder.includes('status: "frozen"'));
assert(!root.includes('exports.recordVerifiedFunding'), 'receipt import must not become an unverified public top-up');
for (const path of ['match /users/{uid}/aiPaidFunding/', 'match /aiFundingReceiptClaims/', 'match /aiFundingEvidenceClaims/', 'match /aiRequestAdmissions/'])
  assert(read('firestore.rules').includes(path));
assert.equal(textRoute.MONTHLY_EUR_MICROS, 2000000); assert.equal(textRoute.RESERVATION_EUR_MICROS, 30000);
assert(read('functions/src/security/owner-ai-budget.js').includes('MONTHLY_LIMIT_EUR_MICROS = 15_000_000'));
assert.equal(JSON.parse(read('functions/config/operating-cost-policy.json')).ownerContribution.monthlyTargetEurMicros, 5000000);
console.log('AI funding: default-off paid net-receipt pool, unchanged operator cap, single prepared transaction, durable admissions and receipt claims. Source evidence only.');
