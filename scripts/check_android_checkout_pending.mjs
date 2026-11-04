// Source guard only. Does not execute payments, crypto or network operations.
import {readFileSync} from 'node:fs';
const root = new URL('../androidApp/src/main/java/com/nash/skyos/', import.meta.url);
const read = path => readFileSync(new URL(path, root), 'utf8');
const storage = read('data/CheckoutPendingStore.kt');
const verification = read('data/CheckoutPendingVerification.kt');
const state = read('ui/viewmodel/CartViewModel.kt');
const client = read('data/HostedMerchCheckoutClient.kt');
const selection = read('data/CheckoutSelection.kt');
const cart = read('data/AppCartStore.kt');
const mutation = read('ui/model/CartMutationPolicy.kt');
const cartScreen = read('ui/screen/CartScreen.kt');
for (const [source, fragments] of [
  [storage, ['noBackupFilesDir', 'AES/GCM/NoPadding', 'AndroidKeyStore', 'updateAAD(uid.toByteArray())', 'AtomicFile']],
  [verification, ['Source.SERVER', 'orderOwnerUid', 'stripeCheckoutSessionId', 'paymentStatus', 'recoverMerchCheckoutRequest']],
  [client, ['startMerchCheckoutV2', 'checkoutRequestID', 'checkoutRequestProtocolVersion', 'currentUser?.uid == ownerUid']],
  [state, ['hasPendingCheckout', 'CheckoutPendingStore.save(ownerUid', 'CheckoutPendingVerification().verify',
    'captureCheckoutSession()', 'AppCartStore.isCurrent(lease)', 'AppCartStore.sessionGeneration']],
  [selection, ['Source.SERVER', 'variant.id == line.variantId', 'line.quantity', 'variant.price > 0']],
  [cart, ['generation += 1', 'epoch != generation', 'pendingGuestMerge', 'needsReview', 'SessionLease',
    'CheckoutPendingStore.saveCart', 'CheckoutSelectionRevalidation().restore']],
]) for (const fragment of fragments) if (!source.includes(fragment)) throw new Error(`Missing checkout contract: ${fragment}`);
if (state.includes('pendingHostedCheckoutItems') || state.includes('R.string.cart_success_checkout_completed')) {
  throw new Error('Browser return must not restore a fresh purchase or claim completed payment');
}
if (state.indexOf('CheckoutPendingStore.save(ownerUid') > state.indexOf('hostedMerchCheckoutClient.startCheckout(')) {
  throw new Error('Persist intent before checkout network request');
}
if (!state.includes('CartMutationPolicy.canEdit(persistence.restoring, persistence.needsReview,') ||
    !state.includes('state.isSubmitting, state.checkoutRecoveryBusy, state.hasPendingCheckout)') ||
    !state.includes('CartMutationPolicy.nextQuantity(cartItem.quantity, delta)') ||
    !cartScreen.includes('editable = uiState.canEditSelection') ||
    !cartScreen.includes('enabled = editable && quantity > 1') ||
    !cartScreen.includes('enabled = editable && quantity < 10') ||
    !cartScreen.includes('enabled = editable,') ||
    !mutation.includes('!restoring && !needsReview && !submitting && !recovering && !pendingCheckout')) {
  throw new Error('Frozen checkout selection must not be editable while submitting/recovering/unresolved');
}
console.log('Android pending-checkout source guard OK; crypto/process-death/payment acceptance still required.');
