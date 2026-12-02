// Source/size/deployment-default guard. IAM, Pub/Sub wiring and real Play behavior need separate acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const base = 'functions/src/payments/';
for (const [name, cap] of [['google-play-contract', 50], ['google-play-account-registry', 80], ['google-play-state', 110],
  ['google-play-rtdn-policy', 120], ['google-play-rtdn-ledger', 150], ['google-play-projection', 100],
  ['google-play-rtdn-store', 150], ['google-play-rtdn-worker', 130], ['google-play-rtdn-exports', 80], ['google-play-native-store', 100]]) {
  const s = read(base + name + '.js'); assert(s.trimEnd().split('\n').length <= cap, name);
  assert(!/require\(["'](?:firebase|google-auth)|\bfetch\(/.test(s), name + ' must use injected infrastructure');
}
const factory = read(base + 'google-play-rtdn-exports.js');
assert(factory.includes('if (env.SKYOS_ENABLE_PLAY_RTDN !== "true") return {}'));
assert(factory.includes('minInstances: 0, maxInstances: 1, concurrency: 1') && factory.includes('serviceAccount'));
assert(!factory.includes('onRequest') && !factory.includes('onCall'));
const worker = read(base + 'google-play-rtdn-worker.js');
assert(worker.indexOf('readRtdn(event, config)') < worker.indexOf('deps.fetchPurchase('));
assert(worker.indexOf('store.prepare(') < worker.indexOf('deps.acknowledge('));
assert(worker.includes('ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED') && worker.includes('ledger.fail('));
assert(!worker.includes('console.') && !worker.includes('logger.'));
const projection = read(base + 'google-play-projection.js');
assert(projection.includes('periodStartEpochSeconds: periodUnchanged ? previous.periodStartEpochSeconds || 0 : 0'));
assert(projection.includes('policyRevision: periodUnchanged && previous.policyRevision ? previous.policyRevision : deleteField()'));
const state = read(base + 'google-play-state.js'); assert(state.includes('play_state_unknown') && state.includes('play_product_unmapped'));
assert(state.includes('needsAcknowledgement: status === "active"'));
const server = read('functions/index.js');
assert(server.includes('Object.assign(exports, createGooglePlayRtdnExports('));
assert(server.includes('googlePlayNativeStore.prepare(') && server.includes('googlePlayNativeStore.apply(preparedReconciliation)'));
assert(!server.includes('function resolveGooglePlaySubscriptionState('), 'native and RTDN must share one pure resolver');
const gate = read(base + 'subscription-purchase-gate.js'); assert(gate.includes('readPlayAccount(tx, db, uid)') && gate.includes('recordPlayAccount(tx, playBinding'));
for (const c of ['playSubscriptionAccounts', 'googlePlayRtdnEvents', 'googlePlayRtdnTokens', 'googlePlayRtdnBudgets']) assert(read('firestore.rules').includes(`match /${c}/`));
const pkg = JSON.parse(read('functions/package.json')), lock = JSON.parse(read('functions/package-lock.json'));
assert.equal(pkg.dependencies['google-auth-library'], lock.packages[''].dependencies['google-auth-library']);
assert.equal(pkg.dependencies['google-auth-library'], lock.packages['node_modules/google-auth-library'].version);
console.log('Play RTDN preparation: default-off opt-in, validated private PubSub contract, shared atomic native/background projection, bounded retries/API reservation, no invented paid-AI period. Source evidence only.');
