// Local source/dependency/default-state checks, not production report access or payout acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import route from '../functions/src/security/vertex-text-route.js';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
for (const file of ['payments/store-net-values', 'payments/google-net-proceeds', 'payments/store-report-tsv',
  'payments/apple-finance-report', 'payments/apple-finance-client', 'payments/store-net-import-ledger',
  'payments/google-net-import', 'payments/apple-net-import', 'payments/apple-net-report-store', 'security/paid-ai-funding-freeze']) {
  const source = read(`functions/src/${file}.js`);
  assert(source.trimEnd().split('\n').length <= 150, `${file}: focused module limit`);
  assert(!/require\(["'](?:firebase|google-auth)/.test(source), `${file}: injected SDK infrastructure`);
}
for (const file of ['google-net-import', 'apple-net-import']) {
  const source = read(`functions/src/payments/${file}.js`);
  assert(source.includes('if (enabled !== true) return async () => ({status: "disabled", credited: false})'));
  assert(source.includes('ledger.claim(') && source.includes('ledger.finish('));
}
const apple = read('functions/src/payments/apple-net-import.js');
assert(!apple.includes('recordFunding('), 'aggregate financial reports must not mint per-user credit');
assert(read('functions/src/payments/apple-finance-report.js').includes('customerAttribution: "unresolved", fundingAllowed: false'));
const client = read('functions/src/payments/apple-finance-client.js');
assert(client.includes('https://api.appstoreconnect.apple.com/v1/financeReports') && client.includes('redirect: "error"'));
assert(client.includes('maxOutputLength: DECODED_LIMIT') && client.includes('15000'));
const google = read('functions/src/payments/google-net-proceeds.js');
assert(google.includes('developerRevenueInBuyerCurrency') && google.includes('provider_net_not_bank_payout'));
const importer = read('functions/src/payments/google-net-import.js');
assert(importer.includes('assertGoogleSubscriptionAccount({uid, purchase})') && importer.includes('expectedPeriod: normalized.period'));
const root = read('functions/index.js');
assert(!root.includes('exports.importStoreNet') && !root.includes('exports.googleNetImporter') && !root.includes('exports.appleNetImporter'));
for (const name of ['storeNetImportAttempts', 'storeNetImportBudgets', 'storeProceedsReports', 'storeProceedsReportVersions'])
  assert(read('firestore.rules').includes(`match /${name}/`));
assert.equal(route.MONTHLY_EUR_MICROS, 2000000);
console.log('Store net import: default-off bounded provider reads, verified Google order net, Apple aggregate quarantine, private journals and no operator budget increase. Source evidence only.');
