// Focused source contracts only; emulator and real store acceptance remain separate.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
for (const file of ['security/paid-ai-period', 'security/paid-ai-terms', 'security/paid-ai-allocation',
  'security/paid-ai-allocation-store', 'payments/paid-ai-store-receipt']) {
  const source = read(`functions/src/${file}.js`);
  assert(source.trimEnd().split('\n').length <= 150, `${file}: focused module budget`);
  assert(!/require\(["'](?:firebase|google-auth)|\bfetch\(/.test(source), `${file}: injected IO boundary`);
}
const store = read('functions/src/security/paid-ai-allocation-store.js');
assert(store.includes('aiPaidContracts') && store.includes('aiPaidTermBudgets') && store.includes('aiPaidTerms'));
assert(store.includes('paid_terms_migration_required') && store.includes('transaction.create(requestRef, result.reservation)'));
assert(store.indexOf('transaction.getAll(') < store.indexOf('commit()'));
assert(read('functions/src/security/paid-ai-reservation.js').includes('return prepareAllocation('));
const terms = read('functions/src/security/paid-ai-terms.js');
assert(terms.includes('product.economicsReviewed !== true') && terms.includes('product.operatingReserveEurMicros'));
assert(terms.includes('product.termBudgetEurMicros > plan.budgetEurMicros * multiplier'));
const root = read('functions/index.js');
assert(root.includes('prepareAiFundingAdmission({transaction,firestore:admin.firestore()'));
const admission = read('functions/src/security/ai-funding-admission.js');
assert(admission.includes('selectFundingPool({enabled: fundingEnabled, role, plan: state.plan})'));
assert(admission.includes('requireFunding: pool === "paid"'));
const appleStore = read('functions/src/payments/apple-native-store.js');
assert(root.includes('appleNativeStore.apply({uid, state: resolvedState})') &&
  appleStore.includes('paidAiPeriod: active ? state.paidAiPeriod || null : null'));
assert(root.includes('paidAiPeriod: normalized.paidAiPeriod || admin.firestore.FieldValue.delete()'));
const receipt = read('functions/src/payments/paid-ai-store-receipt.js');
assert(receipt.includes('paidPolicyEnabled !== true') && receipt.includes('order.orderId !== state.purchaseReference'));
assert(receipt.includes('details.servicePeriodStartTime') && !receipt.includes('purchase.startTime'));
assert(read('functions/src/payments/google-play-rtdn-ledger.js').includes('reserved + 4'));
for (const name of ['aiPaidContracts', 'aiPaidTerms', 'aiPaidTermBudgets'])
  assert(read('firestore.rules').includes(`match /users/{uid}/${name}/`));
console.log('Paid-AI allocation: explicit priced month/year terms, stable account anchor, monthly AND funded-term ledgers, private immutable terms, opt-in verified store proof. Source evidence only.');
