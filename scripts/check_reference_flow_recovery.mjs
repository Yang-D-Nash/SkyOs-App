// Source regression guard only; does not simulate gestures or prove visual parity.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
const detail = read(ios + 'Views/Cart/SubView/MerchandiseDetailView.swift');
assert(detail.includes('guard !didInitializeSelection || selectionProductID != item.id else { return }') &&
  detail.includes('didInitializeSelection = true') && detail.includes('MerchProductOptions.retained(selectedSize, in: availableSizes)'),
  'First product presentation including nil IDs must initialize; returning to the same product retains canonical choices');
assert(detail.includes('availableColors.contains(selectedColor)'), 'Invalid color must not authorize purchase');
const shop = read(android + 'ui/screen/ShopScreen.kt');
assert(shop.includes('colorOptions.any { it.equals(selectedColor, ignoreCase = true) }'), 'Android color selection validation missing');
assert(!shop.includes('selectedColor = colorOptions.firstOrNull().orEmpty()'), 'Refresh must not substitute another color');
assert(read(ios + 'Views/Chat/DirectChatRequestSheet.swift').includes('.interactiveDismissDisabled(busy)'), 'Request may not disappear mid-write');
assert(read(android + 'ui/component/DirectChatRequestDialog.kt').includes('if (!busy) onClose()'), 'Android request back must respect pending write');
for (const file of [ios + 'Views/AI/AIView.swift', android + 'ui/screen/AiScreen.kt']) {
    const source = read(file);
    assert(source.includes('pendingWelcomeStarter') && source.includes('PromptStarterConfirmation'), 'Welcome must protect existing drafts');
    assert(source.includes('presentsCompletedAnswer'), 'Failure must not dismiss composer');
}
assert(read(ios + 'ViewModels/AI/AIChatViewModel.swift').match(/draft = trimmedPrompt/g)?.length === 2,
    'Text and visual failures must restore empty drafts after account-context validation');
assert(read(android + 'ui/viewmodel/AiViewModel.kt').match(/draft = it.draft.ifBlank \{ trimmedPrompt \}/g)?.length === 2,
    'Android failure draft recovery missing');
const music = read(android + 'ui/component/ArtistMusicVideoCatalog.kt');
const cartState = read(android + 'ui/viewmodel/CartViewModel.kt');
const verification = cartState.split('suspend fun verifyPendingCheckout(')[1]?.split('fun closeUnacceptedCheckout()')[0];
const checkoutContext = cartState.split('private fun isCurrentCheckoutContext(')[1]?.split('fun currentCheckoutResumeUrl()')[0];
const recoveryExecution = read(android + 'model/catalog/CheckoutRecoveryExecution.kt');
assert(verification?.includes('val appEpoch = AppSessionStore.sessionGeneration.value') &&
    verification.includes('val isCurrent = { isCurrentCheckoutContext(lease, appEpoch) }') &&
    verification.includes('CheckoutRecoveryExecution.run(') && verification.includes('isCurrent = isCurrent,') &&
    verification.includes('check(isCurrent())') && checkoutContext?.includes('AppCartStore.isCurrent(lease)') &&
    checkoutContext.includes('AppSessionStore.sessionGeneration.value == appEpoch') &&
    checkoutContext.includes('AppSessionStore.currentUser.value?.id == lease.uid') &&
    recoveryExecution.includes('finally {') && recoveryExecution.includes('if (isCurrent()) onBusy(false)'),
    'Checkout cancellation releases busy only through the full current-cart-lease, actual app-epoch and UID chain');
assert(verification.includes('checkoutRecoveryBusy || _uiState.value.isSubmitting'),
    'Do not reconcile a checkout while its creation is still in flight');
const chatStore = read(ios + 'ViewModels/Chat/DirectChatStore.swift');
assert(chatStore.match(/case \.failure:\s+stopLive\(\)/g)?.length === 2,
    'Both live failure paths must invalidate queued callbacks');
const chatConnection = read(ios + 'ViewModels/Chat/DirectChatLiveConnection.swift');
assert(chatStore.includes('connection.add(inboxObservation, generation: generation)') &&
    chatStore.includes('connection.add(messageObservation, generation: generation)') &&
    chatConnection.includes('guard isCurrent(captured) else { observation.cancel(); return false }'),
    'Synchronous listener failures must not leave a newly returned token active');
assert(read(android + 'ui/viewmodel/DirectChatViewModel.kt').includes('onFailure = { disconnect();'),
    'Android message-listener failure must invalidate both streams');
assert(read(ios + 'Services/Chat/FirebaseDirectChatService.swift').includes('accountEpoch.accepts(uid: uid, epoch: epoch)'),
    'iOS chat callable must reject responses from an older A session');
assert(read(android + 'data/repository/FirebaseDirectChatRepository.kt').includes('epoch.accepts(uid, captured)'),
    'Android chat callable must reject responses from an older A session');
assert(chatStore.includes('service.setAccountChangeHandler') && chatStore.includes('outgoing = .init()'),
    'Retained iOS stores must clear private drafts on auth lifecycle changes');
const chatModel = read(android + 'ui/viewmodel/DirectChatViewModel.kt');
assert(chatModel.includes('repository.observeAccountChanges') && chatModel.includes('mutable.value = DirectChatState(sessionRevision') &&
    chatModel.includes('generation == operationGeneration'), 'Retained Android models need private-state reset and old-operation guards');
for (const file of [ios + 'ViewModels/AI/AIChatViewModel.swift', android + 'ui/viewmodel/AiViewModel.kt']) {
    assert(read(file).match(/draftAfterResponse\(/g)?.length === 2, 'Text and visual server rejections need draft recovery');
}
assert(read(ios + 'Views/Chat/DirectChatConversationView.swift').includes('failed: store.error != nil || store.liveError != nil'),
    'Live failure must not be presented as a new empty conversation');
assert(read(android + 'ui/screen/DirectChatScreen.kt').includes('state.error != null || state.liveError != null'),
    'Android live failure must not be presented as an empty conversation');
const artistVideo = read(android + 'ui/component/ArtistVideoCatalogSection.kt');
assert(music.includes('key(catalogContextID, track.trackId)') && artistVideo.includes('key(catalogContextID, group.first().catalogSongId'), 'Song/video UI state must follow stable identity, not display name or position');
console.log('Six-flow recovery source guard passed; not gesture, persistence or device acceptance.');
