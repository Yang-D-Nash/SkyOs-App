// Targeted static inspection, not a behavioral/security test or backend call.
import {readFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {resolve} from 'node:path';
const root = fileURLToPath(new URL('../', import.meta.url));
const read = name => readFileSync(resolve(root, name), 'utf8');
const violations = [];
for (const [file, limit] of [
  ['Models/CartItem/CheckoutResumeRecord.swift', 150],
  ['ViewModels/Cart/CheckoutResumeStore.swift', 200],
  ['Views/Cart/SubView/CartCheckoutRecoveryCard.swift', 100],
]) {
  const source = read(`Skydown App/${file}`);
  if (/^import (Firebase\w*|Security)/m.test(source) || /\b(Firestore|Functions|URLSession|SecItem\w*)\s*[.(]/.test(source) ||
      source.split('\n').length > limit) violations.push(`${file}: preserve focused adapter-free feature layers.`);
}
const sync = read('Skydown App/Services/AI/AIConversationSyncService.swift');
if (sync.includes('weak accumulator') || (sync.match(/\[weak self, accumulator\]/g) || []).length !== 2) {
  violations.push('AI history: both listeners must retain their shared accumulator.');
}
const secure = read('Skydown App/Services/Payments/CheckoutResumePersistence.swift');
if (!secure.includes('kSecAttrAccessibleWhenUnlockedThisDeviceOnly') || !secure.includes('kSecAttrSynchronizable as String: false')) {
  violations.push('Checkout snapshot: retain device-local unlocked-only Keychain policy.');
}
const verify = read('Skydown App/Services/Payments/CheckoutResumeVerification.swift');
if (!verify.includes('getDocument(source: .server)') || !verify.includes('data["orderOwnerUid"] as? String == uid') ||
    !verify.includes('data["stripeCheckoutSessionId"] as? String != sessionID') || /\.(setData|updateData|delete)\(/.test(verify)) {
  violations.push('Checkout verification must remain read-only, server-backed and owner/session-bound.');
}
const cart = read('Skydown App/ViewModels/Cart/CartViewModel.swift');
const start = cart.slice(cart.indexOf('func startHostedCheckout('));
if (start.indexOf('checkoutResume.reserve(checkoutItems)') < 0 ||
    start.indexOf('checkoutResume.reserve(checkoutItems)') > start.indexOf('hostedCheckoutService.startCheckout(')) {
  violations.push('Checkout: persist intent before a potentially committed network request.');
}
const store = read('Skydown App/ViewModels/Cart/CheckoutResumeStore.swift');
if (!store.includes('guard canRestore') || !store.includes('guard generation == identity') || !store.includes('skydownAccountDeletionConfirmed')) {
  violations.push('Checkout: retain terminal-state restore guard, stale-response and local deletion cleanup.');
}
if (violations.length) { process.stderr.write(violations.join('\n') + '\n'); process.exitCode = 1; }
else process.stdout.write('Reliability boundaries OK (source inspection only; no functional/payment/security proof).\n');
