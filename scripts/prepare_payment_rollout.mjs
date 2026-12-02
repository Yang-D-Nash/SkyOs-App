#!/usr/bin/env node
// Offline source/plan inspection only. No Firebase SDK, env loading, provider IO or mutating subprocess.
import {readFileSync, existsSync, lstatSync} from 'node:fs';
import {resolve, relative} from 'node:path';
import {fileURLToPath} from 'node:url';
import {createHash} from 'node:crypto';
import {execFileSync} from 'node:child_process';

const root = fileURLToPath(new URL('../', import.meta.url));
const args = process.argv.slice(2);
if (args.some(arg => !['--json', '--help'].includes(arg))) {
  process.stderr.write('Preparation only: unsupported flag. No --apply, deployment, project override or provider call is available.\n');
  process.exit(2);
}
if (args.includes('--help')) {
  process.stdout.write('node scripts/prepare_payment_rollout.mjs [--json]\nOffline plan validation and source fingerprint; never a release approval or deploy command.\n');
  process.exit(0);
}
const read = path => readFileSync(resolve(root, path), 'utf8');
const plan = JSON.parse(read('docs/release/payment-rollout-plan.json'));
const template = JSON.parse(read('docs/release/payment-provider-acceptance.template.json'));
const index = read('functions/index.js');
const sha = value => createHash('sha256').update(value).digest('hex');
const requireThat = (condition, message) => { if (!condition) throw Error(message); };
const git = (...parameters) => execFileSync('git', ['-c', 'core.fsmonitor=false', ...parameters],
  {cwd: root, encoding: 'utf8', maxBuffer: 4 * 1024 * 1024, env: {...process.env, GIT_OPTIONAL_LOCKS: '0'}});
requireThat(plan.schemaVersion === 1 && plan.mode === 'preparation_only' && plan.deploymentApproved === false && plan.providerCallsApproved === false, 'Plan must stay non-authorizing');
requireThat(plan.productionProjectID === 'skydown-a6add' && plan.region === 'us-central1' && plan.protectedBuild === 10060, 'Unexpected target identity');
requireThat(JSON.parse(read('.firebaserc')).projects.default === plan.productionProjectID, 'Project alias differs; manual review required');
requireThat(JSON.parse(read('firebase.json')).functions.some(value => value.source === 'functions'), 'Unexpected Functions source');
requireThat(template.schemaVersion === 1 && template.planEdition === plan.edition && template.status === 'not_run' && template.productionApproved === false, 'Acceptance template must not claim completed checks');
requireThat(Object.values(template.run).every(value => value === null) &&
  ['technical', 'productOwner', 'costOwner', 'legalAndInvoice'].every(key => template.signoff[key] === null) &&
  template.signoff.releaseDecision === 'not_approved', 'Template must not contain a completed run or signoff');
requireThat(plan.testProjectID === null || /^[a-z][a-z0-9-]{4,28}[a-z0-9]$/.test(plan.testProjectID) && plan.testProjectID !== plan.productionProjectID,
  'Test project must not be production');
const names = new Set(), seenStages = new Set(), stages = [];
for (const stage of plan.stages) {
  requireThat(!seenStages.has(stage.id) && stage.dependsOn.every(id => seenStages.has(id)), 'Duplicate/unsatisfied stage dependency');
  const functions = [];
  for (const entry of stage.functions) {
    requireThat(/^[A-Za-z][A-Za-z0-9]+$/.test(entry.name) && !names.has(entry.name), 'Invalid/duplicate target');
    names.add(entry.name);
    // Inspect only the option literal as text. Never evaluate or require index.js.
    const block = index.match(new RegExp(`^exports\\.${entry.name}\\s*=\\s*(onCall|onRequest)\\(\\{([\\s\\S]*?)\\}`, 'm'));
    requireThat(block?.[1] === entry.kind, `Missing or changed export: ${entry.name}`);
    const options = block[2];
    requireThat(/region:\s*"us-central1"/.test(options), `Region drift: ${entry.name}`);
    requireThat(new RegExp(`timeoutSeconds:\\s*${entry.timeoutSeconds}\\b`).test(options), `Timeout drift: ${entry.name}`);
    if (entry.sdkAppCheck === true) requireThat(/enforceAppCheck:\s*true/.test(options), `App Check weakened: ${entry.name}`);
    if (entry.maxInstances !== null) requireThat(new RegExp(`maxInstances:\\s*${entry.maxInstances}\\b`).test(options), `Instance drift: ${entry.name}`);
    const secretBlock = options.match(/secrets:\s*\[([^\]]*)\]/)?.[1] || '';
    const secrets = [...secretBlock.matchAll(/[A-Za-z][A-Za-z0-9]*/g)].map(match => match[0]);
    requireThat(JSON.stringify([...secrets].sort()) === JSON.stringify([...entry.secrets].sort()), `Secret reference drift: ${entry.name}`);
    functions.push({name: entry.name, kind: entry.kind, region: plan.region, timeoutSeconds: entry.timeoutSeconds,
      sdkAppCheck: entry.sdkAppCheck === true ? 'required_in_source' : 'not_asserted_by_this_plan',
      explicitMaxInstances: entry.maxInstances, secretReferenceNamesOnly: secrets});
  }
  stages.push({id: stage.id, dependsOn: stage.dependsOn, functions}); seenStages.add(stage.id);
}
requireThat(names.size === 10 && ['aiSubscriptionPurchaseGate', 'startMerchCheckoutV2', 'recoverMerchCheckoutRequest'].every(name => names.has(name)), 'Incomplete coordinated scope');
const allowlist = ['syncIosAiSubscriptionStatus', 'syncAndroidAiSubscriptionStatus', 'stripeMerchWebhook',
  'deleteCurrentUserAccount', 'submitMerchOrder', 'startMerchCheckout', 'startAiSubscriptionCheckout',
  'recoverMerchCheckoutRequest', 'aiSubscriptionPurchaseGate', 'startMerchCheckoutV2'];
requireThat(allowlist.every(name => names.has(name)), 'Unexpected target expansion');
requireThat(plan.requiredGates.length === 13 && new Set(plan.requiredGates).size === 13, 'Approval gates changed without review');
requireThat(template.cases.length === 37 && new Set(template.cases.map(row => row.id)).size === template.cases.length, 'Acceptance case identity/count invalid');
for (const row of template.cases) requireThat(row.status === 'not_run' && row.evidence.length === 0 && row.expected, `Fabricated acceptance result: ${row.id}`);
const paths = git('ls-files', '-z', '--cached', '--others', '--exclude-standard', '--', 'functions', 'firebase.json', '.firebaserc', 'firestore.rules', 'firestore.indexes.json', 'storage.rules').split('\0').filter(Boolean);
const rows = [];
for (const path of [...new Set(paths)].sort()) {
  const include = ['functions/index.js', 'functions/package.json', 'functions/package-lock.json', 'firebase.json', '.firebaserc', 'firestore.rules', 'firestore.indexes.json', 'storage.rules'].includes(path) ||
    /^(functions\/src\/|functions\/config\/).+\.(js|json|cer)$/.test(path);
  if (!include || !existsSync(resolve(root, path))) continue;
  const file = resolve(root, path);
  requireThat(!relative(root, file).startsWith('..') && !lstatSync(file).isSymbolicLink(), 'Unsafe source path');
  rows.push([path, sha(readFileSync(file))]);
}
for (const required of ['functions/src/payments/apple-native-store.js', 'functions/src/payments/stripe-merch-reconciler.js', 'functions/src/payments/subscription-account-review.js'])
  requireThat(rows.some(([path]) => path === required), `Runtime source missing: ${required}`);
const status = git('status', '--porcelain=v1', '-z').split('\0').filter(Boolean);
const report = {
  preparationValid: true, releaseDecision: 'NO_GO', deploymentApproved: false, providerAcceptanceVerified: false,
  liveStateRead: false, providerCallsMade: false, budgetsChanged: false,
  planEdition: plan.edition, planSha256: sha(read('docs/release/payment-rollout-plan.json')),
  acceptanceTemplateSha256: sha(read('docs/release/payment-provider-acceptance.template.json')),
  inspectorSha256: sha(read('scripts/prepare_payment_rollout.mjs')),
  sourceCommit: git('rev-parse', 'HEAD').trim(), branch: git('branch', '--show-current').trim(), dirtyWorktree: status.length > 0,
  localSourceFingerprint: sha(JSON.stringify(rows)), fingerprintedFiles: rows.length,
  fingerprintScope: 'tracked_and_nonignored_new_runtime_sources_plus_local_rules_and_project_metadata; NOT deployed config, ignored dotenv, secrets, installed dependencies or Firebase upload bundle',
  localRuleHashes: {firestore: sha(read('firestore.rules')), indexes: sha(read('firestore.indexes.json')), storage: sha(read('storage.rules'))},
  testProjectID: plan.testProjectID, protectedBuild: plan.protectedBuild, stages,
  acceptanceCasesPrepared: template.cases.length, acceptanceCasesRun: 0,
  unresolvedGates: plan.requiredGates,
  exclusions: plan.excludedActivations,
};
if (args.includes('--json')) process.stdout.write(JSON.stringify(report, null, 2) + '\n');
else {
  process.stdout.write(`Preparation valid. Release: NO-GO. No live read/write or provider call.\nCommit: ${report.sourceCommit}\nBranch: ${report.branch}; dirty: ${report.dirtyWorktree}\nLocal fingerprint: ${report.localSourceFingerprint}\n`);
  for (const stage of stages) process.stdout.write(`${stage.id}: ${stage.functions.map(entry => entry.name).join(', ')}\n`);
  process.stdout.write(`${report.acceptanceCasesPrepared} provider cases prepared, 0 executed.\n${report.unresolvedGates.length} approval/evidence gates unresolved.\n`);
}
