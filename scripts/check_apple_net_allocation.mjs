// Focused static guard; not financial-source or runtime acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import route from '../functions/src/security/vertex-text-route.js';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
for (const file of ['payments/apple-allocation-policy', 'payments/apple-allocation-access', 'payments/apple-allocation-approval',
  'payments/apple-allocation-source', 'payments/apple-net-allocation', 'security/apple-funded-source-guard']) {
  const source = read(`functions/src/${file}.js`);
  assert(source.trimEnd().split('\n').length <= 150, `${file}: focused module limit`);
  assert(!/require\(["'](?:firebase|google-auth)/.test(source), `${file}: no SDK initialization`);
  assert(!/\bfetch\s*\(/.test(source), `${file}: no provider calls in allocation transaction`);
}
for (const name of ['apple-allocation-approval', 'apple-net-allocation'])
  assert(read(`functions/src/payments/${name}.js`).includes('if (deps.enabled !== true) return async () => ({status: "disabled", credited: false})'));
const approval = read('functions/src/payments/apple-allocation-approval.js');
for (const marker of ['expectedPolicyHash !== policyHash', 'expectedAiPolicyHash !== aiHash', 'acknowledgePooledFinancing !== true',
  'acknowledgeNotBankPayout !== true', 'fiscal_source_already_claimed', 'source_reapproval_forbidden']) assert(approval.includes(marker));
const allocator = read('functions/src/payments/apple-net-allocation.js');
for (const marker of ['expectedPeriod', 'db.runTransaction', 'next > s.limitEurMicros', 'nextCohort > c.limitEurMicros',
  'receiptKey(context.period)', 'pooled_financing_not_individual_proceeds', 'allocatedNetEurMicros: amount']) assert(allocator.includes(marker));
assert(!allocator.includes('netEurMicros: amount'), 'pooled financing must not masquerade as attributable actual net');
const admission = read('functions/src/security/paid-ai-allocation-store.js');
assert(admission.includes('await readAppleFundedSource(') && admission.includes('appleSourceApproved'));
assert(read('functions/src/payments/apple-net-report-store.js').includes('status: "review_required", contentHash: report.contentHash'));
for (const name of ['storeProceedsReportGates', 'appleNetAllocationReports', 'appleNetAllocationCohorts', 'appleNetAllocationApprovals',
  'appleNetAllocations', 'appleNetAllocationRequests', 'appleNetAllocationPeriodClaims'])
  assert(read('firestore.rules').includes(`match /${name}/{id} { allow read, write: if false; }`));
assert(!read('functions/index.js').includes('createAppleNetAllocator'), 'no public allocation or activation');
assert.equal(route.MONTHLY_EUR_MICROS, 2000000);
console.log('Apple pooled net contract: explicit pinned owner approval, report/cohort/fiscal claims, atomic receipt financing, source revocation and unchanged operator budget. Static evidence only.');
