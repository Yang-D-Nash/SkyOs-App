// Targeted structural guard only. Does not prove native playback, device storage or payment safety.
import assert from 'node:assert/strict';
import {readFileSync, existsSync} from 'node:fs';
const root = new URL('../', import.meta.url);
const read = path => readFileSync(new URL(path, root), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
for (const [path, maxLines] of [
  [ios + 'Models/Music/MusicPreviewController.swift', 210],
  [android + 'ui/model/MusicPreviewSession.kt', 220],
  [ios + 'Models/CartItem/MerchCartAddition.swift', 100],
  [android + 'model/catalog/MerchCartAdditionCommit.kt', 65],
]) {
  const source = read(path);
  assert(source.split('\n').length <= maxLines, `Keep domain contracts focused: ${path}`);
  assert(!/import (?:Firebase|AVFoundation|SwiftUI)|import (?:android\.|androidx\.|com\.google\.firebase)|URLSession|httpsCallable/.test(source),
    `Domain must not own platform/SDK IO: ${path}`);
}
const detail = read(ios + 'Views/Cart/SubView/MerchandiseDetailView.swift');
const shop = read(android + 'ui/screen/ShopScreen.kt');
assert(!existsSync(new URL(ios + 'Views/Shop/MerchFinalConfirmSheet.swift', root)) &&
  !detail.includes('MerchFinalConfirmSheet('), 'Do not restore the iOS-only pre-add confirmation');
const purchaseBar = read(android + 'ui/component/MerchDetailPurchaseBar.kt');
assert(detail.includes('MerchCartAddFeedback(') && shop.includes('MerchDetailPurchaseBar(') &&
  purchaseBar.includes('MerchCartAddFeedback('), 'Both detail views show post-add result through their purchase bars');
const nativeViewport = read(ios + 'Views/Shop/MerchDetailPurchaseViewport.swift');
assert(detail.includes('.modifier(MerchDetailPurchaseViewport {') &&
  nativeViewport.includes('viewportHeight * 0.55') && nativeViewport.includes('ScrollView(.vertical)') &&
  nativeViewport.includes('.scrollBounceBehavior(.basedOnSize)') && !nativeViewport.includes('.id(') &&
  !nativeViewport.includes('MerchCartAddFeedback('), 'The iOS footer fits its single retained subtree and offers scrollable overflow without remounting feedback');
// Phase 4 wraps the detail in the hero stage (one extra indentation level); the bar stays a sibling of the scroll column.
const footerMatch = shop.match(/\n( {12}| {16})\}\n\1MerchDetailPurchaseBar\(/);
const footerOffset = footerMatch ? footerMatch.index : -1;
assert(footerMatch && footerOffset > shop.indexOf('Modifier.weight(1f).verticalScroll(scrollState)'),
  'Android purchase bar is a sibling, not part of scrolling detail content');
assert((shop.match(/onAddToCart\(selectedSize/g) || []).length === 1 &&
  !purchaseBar.includes('onAddToCart(') && purchaseBar.includes('BrandActionButton(actionTitle, onAdd,'), 'One existing guarded cart-add callback, not a second purchase path');
// Ohne Preis nennt der Hero den Hinweis; die Kaufleiste zeigt dann keine Gesamt-Spalte (04.12.).
assert(purchaseBar.includes('if (priceKnown) priceContent()') && shop.includes('else stringResource(R.string.shop_detail_price_after_selection)') &&
  detail.includes('price: hasResolvedPrice ? selectedUnitPrice : nil') &&
  detail.includes('(item.variants.isEmpty || previewVariant != nil)'), 'Unknown selection must not be quoted as an exact price; preview price is independent of checkout availability');
for (const [path, cartLink] of [[ios + 'Views/Shop/MerchCartAddFeedback.swift', 'onGoToCart'],
  [android + 'ui/component/MerchCartAddFeedback.kt', 'onGoToCart']]) {
  const source = read(path);
  assert(source.includes(cartLink) && source.includes('onContinueShopping'), 'Keep explicit cart and browsing return paths');
  assert(!/httpsCallable|startCheckout|createOrder|Firestore/.test(source), 'Cart feedback is not order/payment authority');
  assert(source.includes('shop.cart.add.success.detail') || source.includes('shop_cart_add_success_detail'), 'Success must distinguish local cart from payment');
}
const resume = read(ios + 'ViewModels/Cart/CheckoutResumeStore.swift').split('func commitCartAddition(')[1]?.split('/// Persist intent')[0];
const recordStore = read(ios + 'ViewModels/Cart/CheckoutResumeRecordStore.swift').split('func save(')[1]?.split('func remove(')[0];
assert(resume?.includes('try records.save(updated)') && !resume.includes('record = updated') &&
  recordStore?.includes('uid == updated.ownerUID, writeID == nil') &&
  recordStore.includes('generation == identity, uid == updated.ownerUID, writeID == operation') &&
  recordStore.includes('try persistence.save(updated)') && recordStore.includes('record = updated') &&
  recordStore.indexOf('try persistence.save(updated)') < recordStore.indexOf('generation == identity') &&
  recordStore.indexOf('generation == identity') < recordStore.indexOf('record = updated'),
  'iOS add delegates save-before-publish through the account/generation/write-bound record owner');
const commit = read(android + 'model/catalog/MerchCartAdditionCommit.kt');
assert(commit.includes('try { persist(items) }') && commit.includes('publish(items)') &&
  commit.indexOf('try { persist(items) }') < commit.indexOf('publish(items)') &&
  commit.split('requireCurrent(isCurrent)').length === 3 && commit.includes('if (!isCurrent())'),
  'Android add validates before/after save and publishes only afterward');
const services = read(ios + 'Services/App/AppServices.swift');
assert(services.includes('let musicPreviewSession: MusicPreviewSession') &&
  read(ios + 'SkydownApp.swift').includes('.environmentObject(services.musicPreviewSession)'), 'Wire one shared iOS music session');
for (const path of ['Views/Home/HomeView.swift', 'Views/Music/MusicView.swift', 'Views/Music/ArtistPageView.swift']) {
  const source = read(ios + path);
  assert(source.includes('MusicPreviewSession') && !source.includes('AudioPlayerManager()'), `iOS screen borrows the preview owner: ${path}`);
}
const host = read(android + 'ui/component/MusicPreviewSessionHost.kt');
const foreground = read(android + 'ui/component/MediaForegroundObserver.kt');
assert(host.includes('rememberAppMusicPreviewSession') && host.includes('LocalMusicPreviewSession') &&
  host.includes('MediaForegroundObserver(') && host.includes('owner.session::setForeground') &&
  foreground.includes('Lifecycle.Event.ON_PAUSE') && foreground.includes('setForeground(false)') &&
  foreground.includes('Lifecycle.State.RESUMED') && host.includes('AppSessionStore.sessionGeneration'),
  'Root-lifecycle/account-bound Android session with immediate foreground revocation');
assert(host.includes('addOnDestinationChangedListener') && host.includes('MusicPreviewRootPolicy') &&
  host.includes('setMediaRootVisible'), 'Observe real navigation and gate media-root visibility independently of Activity start');
const app = read(android + 'ui/SkydownApp.kt');
assert(app.includes('rememberAppMusicPreviewSession()') && app.includes('LocalMusicPreviewSession provides'), 'Provide Android preview above route ownership');
const tabs = read(ios + 'Views/MainTabView.swift');
assert(tabs.includes('modalPresentation.activeItem == nil') && tabs.includes('setMediaRootVisible(isMusicPreviewContextVisible)') &&
  tabs.includes('.onChange(of: modalPresentation.activeItem)'), 'Account/settings/cart overlays must not hide an uncontrolled music preview');
const record = read(ios + 'Models/CartItem/CheckoutResumeRecord.swift');
assert(record.includes('validatedCheckoutURL') && record.includes('url.host == "checkout.stripe.com"') &&
  record.includes('url.user == nil, url.password == nil') && record.includes('url.port == nil || url.port == 443'),
  'Resume destination validation stays in the focused record contract with its exact payment-origin allowlist');
const nativePreview = read(ios + 'Utilities/Audio/AudioPlayManager.swift');
assert(nativePreview.includes('startPosition') && nativePreview.includes('cancelPendingSeeks()') &&
  nativePreview.includes('activeGeneration == generation') && nativePreview.includes('guard finished'),
  'Retry seeking must not turn a cancelled or stale completion into playback');
for (const path of [ios + 'Views/Music/MusicFocusWork.swift', android + 'ui/component/MusicFocusWork.kt',
  ios + 'Views/Music/MusicPreviewTrackRow.swift', android + 'ui/component/MusicPreviewSongRow.kt']) {
  const source = read(path);
  assert(/isPaused|paused/.test(source), `Paused is not buffering: ${path}`);
  assert(source.includes('music.player.resume') || source.includes('music_player_resume'), `Explicit resume label: ${path}`);
}
const swiftFeedback = read(ios + 'Views/Shop/MerchCartAddFeedback.swift').split('case .added:')[1].split('case .failed')[0];
const kotlinFeedback = read(android + 'ui/component/MerchCartAddFeedback.kt').split('MerchCartAddState.Added ->')[1].split('is MerchCartAddState.Failed')[0];
assert(swiftFeedback.indexOf('shop.cart.add.action.open_cart') >= 0 &&
  swiftFeedback.indexOf('shop.cart.add.action.open_cart') < swiftFeedback.indexOf('shop.cart.add.action.continue') &&
  kotlinFeedback.indexOf('shop_cart_add_action_open_cart') >= 0 &&
  kotlinFeedback.indexOf('shop_cart_add_action_open_cart') < kotlinFeedback.indexOf('shop_cart_add_action_continue'),
  'Cart is the primary post-add destination, continued browsing the secondary action');
const compactRow = read(android + 'ui/component/MusicPreviewSongRow.kt');
assert(compactRow.indexOf('paused -> stringResource(R.string.music_player_resume)') >= 0 &&
  compactRow.indexOf('paused -> stringResource(R.string.music_player_resume)') <
  compactRow.indexOf('requested -> stringResource(R.string.music_player_pause)') &&
  compactRow.includes('else when (activity)') &&
  compactRow.includes('MusicPreviewActivityPresentation.Paused -> stringResource(R.string.music_player_paused)') &&
  compactRow.includes('MusicPreviewActivityPresentation.Pending -> stringResource(R.string.music_player_waiting)') &&
  read(android + 'ui/model/MusicPreviewActivityPresentation.kt').includes('paused -> Paused'),
  'Paused transport must win over an old requested flag and must not show buffering');
assert(read(android + 'ui/component/ActiveMusicPreviewTransport.kt').includes('music.active.preview.clear') &&
  read(ios + 'Views/Music/MusicActivePreviewBar.swift').includes('music.active.preview.clear'), 'Active preview can be explicitly closed on both platforms');
console.log('Cart/media handoff structure: direct post-add results, save-before-publish, shared preview owners, paused transport and aligned primary actions. Not native/storage/payment acceptance.');
