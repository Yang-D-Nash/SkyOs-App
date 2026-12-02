// Focused structural contract, not provider, Rules or runtime acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const root = read('functions/index.js');
for (const [file, limit] of [['apple-reconciliation-policy', 100], ['apple-native-store', 150],
  ['apple-receipt-batch', 50], ['stripe-merch-reconciler', 150], ['stripe-webhook-handler', 80],
  ['subscription-account-review', 150], ['stripe-subscription-state', 40], ['stripe-subscription-period', 120]]) {
  const source = read(`functions/src/payments/${file}.js`);
  assert(source.trimEnd().split('\n').length <= limit, file);
  assert(!/require\(["'](?:firebase|google-auth)|\bfetch\(/.test(source), `${file}: keep injected IO`);
}
for (const name of ['syncIosAiSubscriptionStatus', 'syncAndroidAiSubscriptionStatus']) {
  const block = root.match(new RegExp(`exports\\.${name}\\s*=\\s*onCall\\(\\{([\\s\\S]*?)\\},\\s*async`));
  assert(block && /enforceAppCheck:\s*true/.test(block[1]) && /maxInstances:\s*3/.test(block[1]));
}
const ios = root.slice(root.indexOf('exports.syncIosAiSubscriptionStatus ='), root.indexOf('exports.confirmMerchOrderPayment ='));
assert(ios.includes('appleNativeStore.apply({uid, state: resolvedState})') && !ios.includes('updateExistingAccountData(') && !ios.includes('saveCanonicalAiEntitlement('));
assert(ios.indexOf('decodeAppStoreTransactions(') < ios.indexOf('appleNativeStore.apply('));
const apple = read('functions/src/payments/apple-native-store.js');
assert(apple.includes('tx.update(userRef,') && apple.includes('tx.set(entitlementRef,') && apple.includes('tx.update(gateRef,'));
assert(apple.includes('apple_verified_receipt_missing') && apple.includes('sameAppleFinancialState'));
const merch = read('functions/src/payments/stripe-merch-reconciler.js');
assert(merch.includes('db.runTransaction(') && merch.includes('await tx.get(orderRef)') && merch.includes('await tx.get(financialRef)'));
assert(merch.indexOf('text(session.id) !== text(order.stripeCheckoutSessionId)') < merch.indexOf('tx.update(orderRef,'));
assert(merch.includes('Number.isSafeInteger(receivedAmountMinor)') && merch.includes('inventory_review_required'));
const stripe = read('functions/src/payments/subscription-account-review.js');
assert(stripe.includes('tx.set(canonicalRef,') && stripe.includes('tx.update(userRef,') && stripe.includes('tx.update(gateRef,'));
assert(stripe.includes('stripe_event_stale') && stripe.includes('provider_conflict') && stripe.includes('stripe_purchase_unbound'));
assert(stripe.includes('resolveStripeEventPeriod({event, object, previous,') && stripe.includes('periodStartEpochSeconds: period.start'));
assert(!/stripeObject\?\.current_period_(?:start|end)/.test(root), 'No legacy period read in composition root');
const periods = read('functions/src/payments/stripe-subscription-period.js');
assert(periods.includes('list.data.length !== 1') && periods.includes('stripe_period_conflict') && periods.includes('stripe_item_period_missing'));
assert(read('functions/src/payments/stripe-subscription-state.js').includes('session.payment_status === "paid" ? "active" : "checkout_pending"'));
assert(root.includes('createStripeWebhookHandler({') && root.includes('reconcileMerch: createStripeMerchReconciler('));
console.log('Payment reconciliation: injected atomic Apple/Stripe projections, transaction-bound merch verification, bounded receipts and strict native App Check. Source checks only.');
