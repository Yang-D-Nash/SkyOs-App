// Targeted source contracts only. No payment, storage, SDK, device or behavioral acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
const between = (source, start, end) => {
  assert(source.includes(start), `Missing source boundary: ${start}`);
  const body = source.split(start)[1];
  assert(body.includes(end), `Missing closing boundary: ${end}`);
  return body.split(end)[0];
};
const precedes = (source, first, second) => source.includes(first) && source.includes(second) &&
  source.indexOf(first) < source.indexOf(second);
for (const [path, limit] of [
  [ios + 'ViewModels/Cart/CheckoutResumeRecordStore.swift', 80],
  [ios + 'ViewModels/Cart/CheckoutResumeStore.swift', 240],
  [ios + 'Views/Cart/SubView/CartCheckoutRecoveryCard.swift', 80],
  [ios + 'Views/Cart/SubView/CartCheckoutConfirmSheet.swift', 200],
  [android + 'model/catalog/CheckoutRecoveryCommit.kt', 50],
  [android + 'ui/component/CartCheckoutRecoveryCard.kt', 160],
  [android + 'ui/model/CartCheckoutReviewPolicy.kt', 60],
  [android + 'ui/component/CartCheckoutReviewDialog.kt', 100],
]) {
  const source = read(path);
  assert(source.trimEnd().split(/\r?\n/).length <= limit, `Keep existing focused boundary: ${path}`);
  assert(!/import (Firebase\w*|Security)|import com\.google\.firebase|URLSession|httpsCallable|SecItem\w*\(/.test(source),
    `Focused recovery layers must not own SDK/device IO: ${path}`);
}
const records = read(ios + 'ViewModels/Cart/CheckoutResumeRecordStore.swift');
const write = between(records, 'func save(', 'func remove(');
assert(write.includes('uid == updated.ownerUID, writeID == nil') && write.includes('let identity = generation') &&
  write.includes('defer { if writeID == operation { writeID = nil } }') &&
  precedes(write, 'writeID = operation', 'try persistence.save(updated)') &&
  precedes(write, 'try persistence.save(updated)', 'generation == identity, uid == updated.ownerUID, writeID == operation') &&
  precedes(write, 'generation == identity', 'record = updated'),
  'Record writes reserve one operation, recheck generation/owner, then publish; no cross-file atomicity claim');
const resume = read(ios + 'ViewModels/Cart/CheckoutResumeStore.swift');
const reservation = between(resume, 'func reserve(', '@discardableResult\n    func attach(');
const attachment = between(resume, 'func attach(', 'func accepts(');
const finish = between(resume, 'private func finish(', 'private func blockStorage(');
assert(precedes(reservation, 'try records.save(updated)', 'pending = true') &&
  attachment.includes('-> Bool') && attachment.includes('guard generation == identity else { return false }') &&
  precedes(attachment, 'try records.save(record)', 'resumeURL = record.validatedCheckoutURL') &&
  precedes(finish, 'try records.save(record)', 'pending = false'),
  'Reservation, attachment and terminal completion cannot publish an unsaved replacement');
assert(precedes(attachment, 'try records.save(record)', 'starting = false; storageBlocked = false'),
  'Storage recovery clears its local block only after the existing adapter confirms the attachment save');
const refresh = between(resume, 'func refresh() async', 'func markStartReturned()');
assert(refresh.includes('guard !Task.isCancelled, !checking, !starting, pending') &&
  refresh.includes('defer { if generation == identity { checking = false } }') &&
  refresh.includes('guard generation == identity, !Task.isCancelled else { return }') &&
  precedes(refresh, 'try await verification.verify(', 'case .paid:') &&
  refresh.includes('case .notFound:') && refresh.includes('return // Absence is not a terminal state.'),
  'Cancellation/old generations cannot publish paid, release another check or restore an unknown request');
const swiftCart = read(ios + 'Views/Cart/CartView.swift');
const swiftVM = read(ios + 'ViewModels/Cart/CartViewModel.swift');
assert(swiftCart.includes('CartSessionContent(accountEpoch: authManager.currentSessionIdentity') &&
  swiftCart.match(/CartSessionContent\(accountEpoch:/g)?.length === 1 &&
  swiftCart.includes('.id(authManager.currentSessionIdentity)') && swiftCart.includes('accountEpoch == authManager.currentSessionIdentity') &&
  swiftCart.includes('.interactiveDismissDisabled(isSubmitting || reviewSubmission.isSubmitting)') && swiftCart.includes('.disabled(!cartVM.canEditSelection)'),
  'Exactly one account-keyed form tree retains same-session drafts and prevents editing frozen checkout selection');
assert(swiftVM.includes('authManager.sessionIdentityChanges.sink') &&
  !swiftVM.includes('authManager.$userSession.values') && swiftVM.includes('observedAuthEpoch != event.epoch') &&
  swiftVM.includes('self.handoverContext = nil') && swiftVM.includes('self.checkoutRequestID = nil'),
  'Canonical synchronous account epochs revoke private checkout state even across rapid A-B-A');
const authRestore = between(swiftVM, 'authSessionObservation = authManager.sessionIdentityChanges.sink', '@discardableResult\n    func addItem(');
assert(precedes(authRestore, 'let restored = self.checkoutResume.activate(uid: event.userID)',
    'guard self.observedAuthEpoch == event.epoch, authManager.currentSessionIdentity == event.epoch,') &&
  precedes(authRestore, 'self.observedUID == event.userID else { return }', 'self.items = restored') &&
  precedes(authRestore, 'self.items = restored', 'self.loadingSavedCart = false'),
  'Synchronous account restoration rechecks the originating epoch/UID after a reentrant load before publishing or releasing its loading flag');
const mutation = between(swiftVM, 'var canEditSelection:', '\n    init(');
for (const gate of ['hasCurrentAccountContext', 'checkoutRequestID == nil', '!checkoutResume.pending',
  '!checkoutResume.checking', '!checkoutResume.starting', '!checkoutResume.storageBlocked']) assert(mutation.includes(gate));
const start = between(swiftVM, 'func startHostedCheckout(', '@discardableResult\n    func acceptsHostedCheckoutRedirect(');
assert(start.includes('let authEpoch = authManager.currentSessionIdentity') &&
  precedes(start, 'checkoutResume.reserve(checkoutItems)', 'hostedCheckoutService.startCheckout(') &&
  precedes(start, 'let attached = checkoutResume.attach(session)', 'guard attached, !checkoutResume.storageBlocked') &&
  precedes(start, 'guard attached, !checkoutResume.storageBlocked', 'items.removeAll()') &&
  start.includes('authManager.currentSessionIdentity == authEpoch'),
  'Provider replies require the actual login epoch and persisted attachment before clearing the visible cart');
const swiftSubmit = between(swiftCart, 'private func submitOrderAsync()', 'private func populateContactDetails()');
assert(swiftSubmit.includes('guard isCurrentFormSession, !isSubmitting, canSubmitOrder') &&
  /guard isCurrentFormSession else \{ return false \}\s+openURL\(session\.checkoutURL\)/.test(swiftSubmit) &&
  /guard isCurrentFormSession else \{ return false \}\s+if didSubmit/.test(swiftSubmit),
  'Old form responses cannot open payment/mail destinations or publish a new account highlight');
const swiftReview = read(ios + 'Views/Cart/SubView/CartCheckoutConfirmSheet.swift');
assert(swiftCart.includes('CartCheckoutConfirmSheet(') && !swiftCart.includes('struct CartCheckoutConfirmSheet:') &&
  swiftReview.includes('struct CartCheckoutConfirmSheet: View') && swiftReview.includes('CartCheckoutReviewItems(items: display.items, colorScheme: colorScheme)') &&
  swiftReview.includes('isLoading: isSubmitting') &&
  swiftReview.includes('isEnabled: !isSubmitting') && swiftReview.includes('submittedDisplay = display\n                            onConfirm()') &&
  swiftReview.includes('action: onCancel') && swiftReview.includes('.fixedSize(horizontal: false, vertical: true)'),
  'The supplied-value native iOS review is a focused leaf retaining all summary, adaptive and guarded actions');

const swiftReturn = read(ios + 'Models/CartItem/HostedCheckoutReturnContext.swift');
const kotlinReturn = read(android + 'model/catalog/CheckoutReturnLink.kt');
assert(swiftReturn.includes('event.orderID != nil || event.sessionID != nil') &&
  swiftReturn.includes('returnedOrder != orderID') && swiftReturn.includes('returnedSession != sessionID') &&
  kotlinReturn.includes('event.orderId == null && event.sessionId == null') &&
  kotlinReturn.includes('event.orderId != orderId') && kotlinReturn.includes('event.sessionId != sessionId'),
  'Browser returns require a matching order/session correlation, not a success label alone');
const androidVM = read(android + 'ui/viewmodel/CartViewModel.kt');
const checkoutContext = between(androidVM, 'private fun isCurrentCheckoutContext(', 'fun currentCheckoutResumeUrl()');
assert(checkoutContext.includes('AppCartStore.isCurrent(lease)') &&
  checkoutContext.includes('AppSessionStore.sessionGeneration.value == appEpoch') &&
  checkoutContext.includes('AppSessionStore.currentUser.value?.id == lease.uid'),
  'The actual recovery context helper checks cart lease, canonical app epoch and current account identity');
const redirect = between(androidVM, 'fun handleCheckoutRedirect(', 'suspend fun verifyPendingCheckout(');
assert(redirect.includes('CheckoutReturnContext(pending.orderId.orEmpty(), pending.sessionId).accepts(event)') &&
  redirect.includes('val appEpoch = AppSessionStore.sessionGeneration.value') &&
  redirect.includes('if (isCurrentCheckoutContext(lease, appEpoch)) verifyPendingCheckout()') && !redirect.includes('paid'),
  'A correlated Android return only starts current-session server reconciliation');
const verification = between(androidVM, 'suspend fun verifyPendingCheckout(', 'suspend fun restorePendingCheckoutSelection(');
assert(verification.includes('CheckoutRecoveryExecution.run(') && verification.includes('recordRecoveryOutcome(') &&
  verification.includes('val isCurrent = { isCurrentCheckoutContext(lease, appEpoch) }') &&
  verification.includes('isCurrent = isCurrent,') &&
  /verify\(uid, pending\)\s+currentCoroutineContext\(\).ensureActive\(\)\s+check\(isCurrent\(\)\)/.test(verification) &&
  !verification.includes('CheckoutSelectionRevalidation().restore') && !verification.includes('setItems(') &&
  !verification.includes('commitRecoveredCheckout('), 'Status checks cannot silently restore or overwrite a selection');
const restore = between(androidVM, 'suspend fun restorePendingCheckoutSelection(', 'fun closeUnacceptedCheckout()');
assert(precedes(restore, 'if (!outcome.terminal || outcome.paid)', 'AppCartStore.commitRecoveredCheckout(') &&
  restore.includes('CheckoutSelectionRevalidation().restore(uid, pending.selection)') &&
  restore.includes('val isCurrent = { isCurrentCheckoutContext(lease, appEpoch) }') &&
  restore.includes('val operationContext = currentCoroutineContext()') && restore.includes('isCurrent = isCurrent,') &&
  restore.includes('isContextCurrent = { isCurrent() && operationContext.isActive }') &&
  /restore\(uid, pending.selection\)\s+currentCoroutineContext\(\).ensureActive\(\)\s+check\(isCurrent\(\)\)/.test(restore) &&
  restore.includes('removePendingCheckout(uid, pending.requestId, lease, appEpoch)'),
  'Only explicit terminal-unpaid recovery can replace the cart after current-catalog validation');
const close = between(androidVM, 'fun closeUnacceptedCheckout()', 'private fun recordRecoveryOutcome(');
assert(close.includes('val isCurrent = { isCurrentCheckoutContext(lease, appEpoch) }') &&
  /closeUnaccepted\(uid, record\)\s+currentCoroutineContext\(\).ensureActive\(\)\s+check\(isCurrent\(\)\)/.test(close) &&
  close.includes('finally {\n                if (isCurrent()) _uiState.update'),
  'Explicit closure rechecks coroutine activity plus app/cart/account context before publication and busy release');
const pendingRemoval = between(androidVM, 'private fun removePendingCheckout(', 'private fun reportRecoveryFailure(');
assert(pendingRemoval.match(/check\(isCurrentCheckoutContext\(lease, appEpoch\)\)/g)?.length === 2 &&
  pendingRemoval.includes('CheckoutPendingStore.load(uid)?.requestId == requestId') &&
  precedes(pendingRemoval, 'CheckoutPendingStore.load(uid)?.requestId == requestId', 'CheckoutPendingStore.remove(uid)'),
  'Pending consumption is request-correlated and fenced before and after the actual storage call');
const outcome = between(androidVM, 'private fun recordRecoveryOutcome(', 'private fun removePendingCheckout(');
const recoveryFailure = between(androidVM, 'private fun reportRecoveryFailure(', 'private fun isCurrentCheckoutContext(');
assert(outcome.includes('if (outcome.terminal && outcome.paid)') &&
  outcome.includes('throw ConfirmedCheckoutPersistenceFailure(error)') &&
  recoveryFailure.includes('if (isCurrentCheckoutContext(lease, appEpoch))') &&
  recoveryFailure.includes('if (failure is ConfirmedCheckoutPersistenceFailure)'),
  'A confirmed payment followed by local cleanup failure retains a distinct current-context diagnostic, not an invented unpaid state');
const commit = read(android + 'model/catalog/CheckoutRecoveryCommit.kt');
assert(precedes(commit, 'persist()', 'finishPending()') && precedes(commit, 'finishPending()', 'publish()') &&
  commit.match(/check\(isCurrent\(\)\)/g)?.length === 3,
  'Recovery persists a replacement before consuming pending intent or publishing, with three current-context gates');
const androidCart = read(android + 'data/AppCartStore.kt');
const recovery = between(androidCart, 'fun commitRecoveredCheckout(', '\n    fun clear()');
assert(recovery.includes('mutableItems.value == before') &&
  recovery.includes('isCurrent = { isCurrent(lease) && isContextCurrent() && mutableItems.value == before') &&
  recovery.includes('persist = { CheckoutPendingStore.saveCart("account/${lease.uid}", replacement) }') &&
  recovery.includes('finishPending = finishPending') &&
  recovery.includes('publish = {\n                mutableItems.value = restored'),
  'The actual app store wires the injected ordering policy instead of swallowing replacement save failures');
const androidScreen = read(android + 'ui/screen/CartScreen.kt');
assert(androidScreen.includes('viewModel.handleCheckoutRedirect(event)') &&
  androidScreen.includes('val recoveryGeneration = checkoutSessionGeneration') &&
  androidScreen.includes('val recoveryAppGeneration = accountSessionGeneration') &&
  androidScreen.includes('AppCartStore.sessionGeneration.value == recoveryGeneration &&') &&
  androidScreen.includes('AppSessionStore.sessionGeneration.value == recoveryAppGeneration') &&
  androidScreen.includes('CartCheckoutRecoveryCard(contextKey = "$recoveryGeneration|$recoveryAppGeneration"') &&
  androidScreen.includes('if (isCurrentRecoveryContext()) viewModel.verifyPendingCheckout()') &&
  androidScreen.includes('if (isCurrentRecoveryContext()) viewModel.restorePendingCheckoutSelection()') &&
  androidScreen.includes('viewModel.currentCheckoutResumeUrl() == url'),
  'Native Android check, restore and resume are separate current-context actions');
for (const path of [ios + 'Views/Cart/SubView/CartCheckoutRecoveryCard.swift',
  android + 'ui/component/CartCheckoutRecoveryCard.kt']) {
  const card = read(path);
  assert((card.includes('store.refresh()') || card.includes('onCheck')) &&
    card.includes('onRestore') && (card.includes('store.resumeURL') || card.includes('resumeUrl')),
    'Each native recovery card separately presents checking, explicit restore and an existing checkout');
}
const swiftCard = read(ios + 'Views/Cart/SubView/CartCheckoutRecoveryCard.swift');
assert(swiftCard.includes('let context = store.actionContext') &&
  swiftCard.includes('guard confirmationContext == store.actionContext, !busy') &&
  swiftCard.includes('guard store.actionContext == context, store.resumeURL == url') &&
  swiftCard.includes('.onChange(of: store.actionContext)') && swiftCard.includes('try store.discardRestorableSelection()'),
  'Recovery confirmation and browser destination are bound to the actual stored request/session context');
const swiftCheck = between(swiftCard, 'if store.pending {', 'if store.canRestore {');
assert(swiftCard.includes('private var busy: Bool { store.checking || store.starting }') &&
  swiftCheck.includes('isEnabled: !busy, isLoading: busy') && !swiftCheck.includes('storageBlocked') &&
  swiftCard.includes('isEnabled: !busy && !store.storageBlocked') &&
  swiftCard.includes('.disabled(busy || store.storageBlocked)') &&
  swiftCard.includes('if let url = store.resumeURL, !store.storageBlocked'),
  'Safe status rechecking stays available after a storage failure; restore, discard and resume remain separately blocked');
const androidCard = read(android + 'ui/component/CartCheckoutRecoveryCard.kt');
assert(androidCard.includes('contextKey: String') && androidCard.includes('remember(contextKey)'),
  'Recovery confirmation state resets with the combined cart and app epoch, not an unkeyed saved dialog');
const cartRoute = between(read(android + 'ui/SkydownApp.kt'), 'composable("cart")', 'composable("ai")');
assert(swiftCard.includes('guard store.actionContext == context else { return }; onOpenOrders()') &&
  androidCard.includes('text = stringResource(R.string.cart_resume_orders), onClick = onOpenOrders') &&
  androidScreen.includes('onOpenOrders = { if (isCurrentRecoveryContext()) onOpenOrders() }') &&
  cartRoute.includes('CartScreen(') && cartRoute.includes('onOpenOrders = { notificationOrderID = null; showOrders = true }'),
  'Both recovery cards expose the actual orders destination, with a current-context callback and real root wiring');
const reviewPolicy = read(android + 'ui/model/CartCheckoutReviewPolicy.kt');
for (const field of ['items', 'name', 'email', 'whatsApp', 'shippingStreet', 'shippingAddressExtra',
  'shippingPostalCode', 'shippingCity', 'shippingCountry', 'message', 'selectedPaymentMethod',
  'commerceSettings', 'paymentMethods', 'isLoggedIn', 'isAdmin', 'isStoreOpen']) {
  assert(reviewPolicy.includes(`shown.${field} == current.${field}`), `Android review rechecks current field: ${field}`);
}
assert(androidVM.includes('CartCheckoutReviewPolicy.sameSource(') &&
  androidScreen.includes('CartCheckoutReviewDialog(items = source.items,') &&
  androidScreen.includes('pendingReview !== review') &&
  androidScreen.includes('AppCartStore.sessionGeneration.value == review.cartGeneration'),
  'The frozen Android review is consumed by actual source/context validation, not a detached unused helper');
const keys = ['cart.resume.title', 'cart.resume.message', 'cart.resume.return_hint', 'cart.resume.check',
  'cart.resume.checking', 'cart.resume.open', 'cart.resume.close', 'cart.resume.close.title',
  'cart.resume.close.body', 'cart.resume.close.confirm', 'cart.resume.discard', 'cart.resume.discard.title',
  'cart.resume.discard.body', 'cart.resume.discard.confirm', 'cart.resume.orders', 'cart.resume.discard.failed',
  'cart.recovery.restore', 'cart.review.changed'];
const decodeXML = value => value.replaceAll('&amp;', '&').replaceAll('&lt;', '<').replaceAll('&gt;', '>')
  .replaceAll('&quot;', '"').replaceAll('&apos;', "'").replaceAll("\\'", "'");
for (const language of ['de', 'en']) {
  const swiftCopy = read(ios + `${language}.lproj/Localizable.strings`);
  const androidCopy = read(`androidApp/src/main/res/${language === 'de' ? 'values-de' : 'values'}/strings.xml`);
  for (const key of keys) {
    const escaped = key.replaceAll('.', '\\.');
    const swiftMatches = [...swiftCopy.matchAll(new RegExp(`^"${escaped}" = "([^"\\n]*)";`, 'gm'))];
    const androidMatches = [...androidCopy.matchAll(new RegExp(`<string name="${key.replaceAll('.', '_')}">([^<]*)</string>`, 'g'))];
    assert.equal(swiftMatches.length, 1, `One iOS ${language} recovery label: ${key}`);
    assert.equal(androidMatches.length, 1, `One Android ${language} recovery label: ${key}`);
    assert(swiftMatches[0][1].trim().length > 0, `Nonempty ${language} recovery label: ${key}`);
    assert.equal(swiftMatches[0][1], decodeXML(androidMatches[0][1]), `Paired ${language} recovery label: ${key}`);
  }
}
console.log('Cart/checkout return source wiring passed: session-isolated forms, correlated server checks and guarded local recovery ordering. Not native/storage/payment acceptance; legacy nonhosted submission idempotency is outside this guard.');
