// Focused structural checks, not current Apple status, deployed config or cryptographic acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
for (const [name, limit] of [['apple-current-proof', 100], ['apple-current-status-policy', 160], ['apple-current-status-sync', 100]]) {
  const source = read(`functions/src/payments/${name}.js`);
  assert(source.trimEnd().split('\n').length <= limit, name);
  assert(!/require\(["'](?:firebase|@apple)|\bfetch\(/.test(source), `${name}: no SDK/provider IO`);
}
const auth = read('functions/src/payments/apple-status-auth.js'), source = read('functions/src/payments/apple-status-source.js');
assert(auth.trimEnd().split('\n').length <= 120 && source.trimEnd().split('\n').length <= 40);
assert(!/process\.env|readFile|\bfetch\(|\b(?:console|logger)\./.test(auth), 'No secret discovery, transport or token logging in signer');
assert(auth.includes('config.enabled !== true') && auth.includes('config.purpose !== "app_store_server_api"'));
assert(auth.includes('"ES256"') && auth.includes('exp: iat+300') && auth.includes('dsaEncoding: "ieee-p1363"'));
assert(auth.includes('namedCurve !== "prime256v1"') && source.includes('createAppleStatusTokenSupplier({readCredential, now})'));
const root = read('functions/index.js'), sync = read('functions/src/payments/apple-current-status-sync.js');
const ios = root.slice(root.indexOf('exports.syncIosAiSubscriptionStatus ='), root.indexOf('exports.confirmMerchOrderPayment ='));
assert(ios.includes('await appleCurrentStatusSync.resolve({uid, decodedTransactions: decodeResult.decodedTransactions,'));
assert(ios.indexOf('appleCurrentStatusSync.resolve(') < ios.indexOf('appleNativeStore.apply('));
assert(!ios.includes('resolveAppStoreSubscriptionState(') && !ios.includes('request.data?.currentStatus'));
assert(sync.includes('typeof readStatus !== "function"') && sync.includes('apple_current_service_unavailable'));
assert(sync.includes('allowSandbox = false') && sync.includes('timeoutMillis > 12000') && sync.includes('controller.abort()'));
const binding = root.slice(root.indexOf('const appleCurrentStatusSync ='), root.indexOf('const registerVerifiedPlayAccount ='));
assert(binding.includes('readStatus: createAuthenticatedAppleStatusReader({readCredential: () => appleStatusCredentials.value()})'),
  'Authenticated source must be explicitly wired; no environment/file fallback');
assert(/secrets:\s*\[appleStatusCredentials\]/.test(ios), 'Apple status credential belongs only to the iOS sync callable');
assert(root.includes('defineSecret("APPLE_STATUS_CREDENTIALS")') && [...root.matchAll(/secrets:\s*\[appleStatusCredentials\]/g)].length === 1);
const verifier = read('functions/src/payments/app-store-subscriptions.js');
assert(verifier.includes('verifyAndDecodeRenewalInfo(signedPayload)') && verifier.includes('apple_status_verifier_scope_invalid'));
const policy = read('functions/src/payments/apple-reconciliation-policy.js'), store = read('functions/src/payments/apple-native-store.js');
assert(policy.includes('assertAppleCurrentProof(state, now, fail, uid)') && policy.includes('apple_current_status_stale'));
assert(store.includes('appleObservationFields(state, previous)') && store.includes('limitsChanged ? active ?'));
assert(store.includes('state.currentStatusProof.statusCode') && store.includes('tx.set(entitlementRef, observation, {merge: true})'));
const client = read('functions/src/payments/apple-status-client.js');
assert(client.includes('/inApps/v1/subscriptions/') && client.includes('redirect: "error"') && client.includes('bytes > 600000'));
assert(client.includes('https://api.storekit.apple.com') && client.includes('https://api.storekit-sandbox.apple.com'));
console.log('Apple current status: verified-current proof, bound scoped authentication, bounded source and monotonic observations. Static only; no live credential/provider acceptance.');
