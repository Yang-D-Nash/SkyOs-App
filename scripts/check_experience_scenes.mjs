// Targeted scene/source inspection. Not native rendering, gestures, image delivery or cost proof.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
const home = read(ios + 'Views/Home/HomeOpeningScene.swift');
const kotlinHome = read(android + 'ui/screen/HomeOpeningScene.kt');
const work = read(ios + 'Views/Music/MusicFocusWork.swift');
const kotlinWork = read(android + 'ui/component/MusicFocusWork.kt');
const workFinish = read(ios + 'Views/Music/MusicWorkFinish.swift');
const kotlinWorkFinish = read(android + 'ui/component/MusicWorkFinish.kt');
const videoSelection = read(ios + 'Views/Music/VideoClipSelectionRow.swift');
const kotlinVideoSelection = read(android + 'ui/component/VideoClipSelectionRow.kt');
const composer = read(ios + 'Views/Chat/DirectChatComposer.swift');
const kotlinComposer = read(android + 'ui/component/DirectChatComposer.kt');
const buyerChoice = read(ios + 'Views/Shop/MerchBuyerChoiceButton.swift');
const kotlinBuyerChoice = read(android + 'ui/component/MerchBuyerChoiceButton.kt');
const aiMode = read(ios + 'Views/AI/AIWorkspaceModeButton.swift');
const kotlinAiMode = read(android + 'ui/component/AiWorkspaceModeButton.kt');
const settingsArea = read(ios + 'Views/Settings/SettingsAreaButton.swift');
const kotlinSettingsArea = read(android + 'ui/component/SettingsAreaButton.kt');
const shop = read(ios + 'Views/Shop/ShopCollectionOpeningHeader.swift');
const kotlinShop = read(android + 'ui/component/ShopCollectionOpeningHeader.kt');
for (const [swift, kotlin, tokens] of [
  [home, kotlinHome, ['photoHeight', 'accessiblePhotoHeight', 'readingInset', 'accessibleReadingInset',
    'markWidth', 'markHeight', 'scenePadding', 'brandSpacing', 'contentSpacing',
    'headlineMinimum', 'headlineMaximum', 'headlineWidthScale', 'sceneWidthScale']],
  [work, kotlinWork, ['artworkSize', 'transportSize', 'transportIconSize']],
  [workFinish, kotlinWorkFinish, ['artworkRadius', 'artworkShadow', 'restingShadow', 'activeShadow',
    'restingOffset', 'activeOffset', 'rimOpacity', 'duration']],
  [videoSelection, kotlinVideoSelection, ['iconSize', 'horizontalInset', 'radius', 'selectedTint', 'duration']],
  [composer, kotlinComposer, ['maxUnits', 'countdownThreshold', 'visibleLines', 'actionSize', 'activitySize']],
  [buyerChoice, kotlinBuyerChoice, ['minimumWidth', 'minimumHeight', 'radius', 'gap', 'inset', 'iconSize',
    'selectedTint', 'idleTint', 'selectedBorder', 'idleBorder', 'duration']],
  [aiMode, kotlinAiMode, ['minimumHeight', 'radius', 'iconSize', 'gap', 'headerInset', 'inset', 'titleSize', 'subtitleSize']],
  [settingsArea, kotlinSettingsArea, ['minimumWidth', 'minimumHeight', 'iconSize', 'checkSize', 'inset', 'gap', 'radius', 'selectedTint']],
  [shop, kotlinShop, ['markSize', 'campaignLead', 'campaignHeight', 'featuredHeight',
    'accessibleFeaturedHeight', 'thumbnailHeight', 'shelfWidth', 'accessibleShelfWidth']],
]) {
  for (const token of tokens) {
    const a = Number(swift.match(new RegExp(`static let ${token}[^=\\n]*= (\\d+(?:\\.\\d+)?)`))?.[1]);
    const b = Number(kotlin.match(new RegExp(`val ${token} = (\\d+(?:\\.\\d+)?)`))?.[1]);
    assert(Number.isFinite(a) && a === b, `Scene token must be paired: ${token}`);
  }
}
for (const code of [home, kotlinHome, work, kotlinWork, workFinish, kotlinWorkFinish, videoSelection, kotlinVideoSelection, buyerChoice, kotlinBuyerChoice, aiMode, kotlinAiMode, settingsArea, kotlinSettingsArea, shop, kotlinShop]) {
  assert(!/Firestore|httpsCallable|generateContent|URLSession|repeatForever|infiniteRepeatable/.test(code),
    'Scenes compose presentation, not infrastructure or idle loops');
}
const aiHub = read(ios + 'Views/MainTabView.swift');
const kotlinAiHub = read(android + 'ui/screen/AiHubScreen.kt');
assert(aiHub.includes('selected: mode == currentMode && !showsWorkflowWorkspace') &&
  kotlinAiHub.includes('isSelected = mode == AiHubMode.Bot && !showsWorkflowWorkspace') &&
  kotlinAiHub.includes('isSelected = mode == AiHubMode.Agent && !showsWorkflowWorkspace'),
  'Workflow workspace must not falsely mark a chat mode as selected');
assert(aiHub.includes('Text(AppLocalized.text("ai.workspace.workflows"') &&
  kotlinAiHub.includes('Text(stringResource(R.string.ai_workspace_workflows)') &&
  aiHub.includes('Button { onToggleWorkflow(); GuidedToolsTour.shared.tapped(2) }') &&
  kotlinAiHub.includes('TextButton(onClick = onClick'),
  'Workflow destination has a visible native action label on both platforms');
assert(kotlinAiHub.includes('if (mode == AiHubMode.Agent) MaterialTheme.colorScheme.skydownAccentMystic()') &&
  kotlinAiHub.includes('val accent = MaterialTheme.colorScheme.skydownAccentHighlight()'),
  'Agent and workflow use named Skydown color roles instead of swapped theme slots');
assert(!/lineLimit|maxLines|TextOverflow/.test(aiMode + kotlinAiMode) && aiMode.includes('Button(action: onSelect)') &&
  kotlinAiMode.includes('onClick = onSelect'),
  'Mode purpose stays readable and reselect remains available for guided practice');
assert(videoSelection.includes('if !isSelected { SkydownHaptics.selection() }') &&
  videoSelection.includes('onSelect()') && !videoSelection.includes('guard !isSelected else { return }') &&
  kotlinVideoSelection.includes('if (!selected)') && kotlinVideoSelection.includes('onSelect()') &&
  kotlinVideoSelection.includes('.selectable(selected = selected') && videoSelection.includes('.isSelected'),
  'Video focus rows return to the existing player even on reselect without repeating selection haptics');
assert(read(android + 'ui/screen/VideoHubScreen.kt').includes('if (selectedVideoId != video.id) { nativePosition.capture(); player.pause() }'),
  'Only a different selection captures/pauses the old work; returning to the current video keeps playback intact');
assert(videoSelection.includes('accessibilityReduceMotion') && kotlinVideoSelection.includes('rememberSkydownReduceMotion()'),
  'Selection light respects reduced motion');
assert(read(android + 'ui/component/VideoCatalogBrowser.kt').includes('VideoClipSelectionRow(title = video.title') &&
  read(android + 'ui/component/VideoCatalogBrowser.kt').includes('video.catalogChannel.ifBlank { video.projectName }'),
  'Android browser uses the paired focus row and the same channel/project context');
const swiftPending = read(ios + 'Utilities/Design/SkydownLottieAccent.swift');
const kotlinPending = read(android + 'ui/component/SkydownLottieAccent.kt');
assert(composer.includes('canSend || sending ? material.surface') && composer.includes('if sending {') &&
  composer.includes('SkydownLottieAccent(kind: .pending') && composer.includes('.disabled(!canSend)') &&
  kotlinComposer.includes('disabledContainerColor = sendSurface') &&
  kotlinComposer.includes('animateColorAsState(if (canSend || sending) surface') &&
  kotlinComposer.includes('if (sending) SkydownLottieAccent') &&
  kotlinComposer.includes('enabled = canSend') && kotlinComposer.includes('!busy && !sending') &&
  swiftPending.includes('suppressed: reduceMotion || lowPower') && swiftPending.includes('coordinator.policy.decide') &&
  kotlinPending.includes('suppressed = reduceMotion || environment.lowPower') && kotlinPending.includes('policy.decide('),
  'Actual sending keeps its measured material and a reduced-motion fallback without becoming sendable again');
assert(buyerChoice.includes('if !selected') && kotlinBuyerChoice.includes('if (!selected)') &&
  buyerChoice.includes('accessibilityReduceMotion') && kotlinBuyerChoice.includes('rememberSkydownReduceMotion()'),
  'Buyer choices preserve the current selection and respect reduced motion');
assert(read(android + 'ui/component/MerchBuyerPickers.kt').includes('!constraints.hasBoundedWidth'),
  'Adaptive choice grid must not derive an unbounded column count');
const buyerScreen = read(android + 'ui/screen/ShopScreen.kt');
assert(buyerScreen.includes('onColorChange = { if (selectedColor != it) selectedColor = it }') &&
  buyerScreen.includes('if (sizeOptions.none { it.equals(selectedSize, ignoreCase = true) }) selectedSize = ""'),
  'Color choice keeps compatible sizes; actual available sizes remain authoritative');
assert(work.includes('!isPaused') && kotlinWork.includes('!paused && !failed') &&
  kotlinWork.includes('paused -> stringResource(R.string.music_player_resume)') &&
  kotlinWork.indexOf('paused -> stringResource(R.string.music_player_resume)') <
    kotlinWork.indexOf('requested -> stringResource(R.string.music_player_pause)'),
  'Paused work must not show a stale loading/request action');
assert(workFinish.includes('accessibilityReduceMotion') && kotlinWorkFinish.includes('rememberSkydownReduceMotion()'),
  'State-driven depth must respect reduced motion on both platforms');
for (const code of [home, kotlinHome]) {
  assert(code.includes('HomeCinemaBackdrop') && code.includes('home.work.open'), 'Photographic Home has a real destination');
  assert(!/RoundedRectangle|RoundedCornerShape|\.border\(/.test(code), 'Home is not another framed photo card');
  const shadows = code.match(/\.shadow\(/g) ?? [];
  assert(shadows.length === 0 || (shadows.length === 1 &&
    code.includes('.shadow(color: .black.opacity(0.48), radius: HomeCinemaFinishTokens.titleShadow')),
    'Only typography receives the scoped shadow, not the whole photographic scene');
}
for (const code of [work, kotlinWork]) {
  assert(code.includes('track.trackName') && code.includes('music.stage.transport') && /music.player.pause|music_player_pause/.test(code),
    'The real work leads a visible, cancellable transport');
  assert(!/MusicPreviewTrackRow|MusicPreviewSongRow|createSkydownMediaPlayer|AudioPlayerManager\(/.test(code),
    'Work stage is distinct from the compact row and must not create another player');
}
assert(read(ios + 'Views/Music/MusicListeningStage.swift').includes('MusicFocusWork(') &&
  read(android + 'ui/component/MusicListeningStage.kt').includes('MusicFocusWork('), 'Work stage must be wired on both platforms');
const music = read(ios + 'Views/Music/MusicView.swift');
const kotlinMusic = read(android + 'ui/screen/MusicScreen.kt');
assert(music.includes('searchPlayback') &&
  !/\.onChange\(of: artistSearch\)[^{]*\{[\s\S]{0,180}audioManager\.stop\(\)/.test(music),
  'Typing an artist query must not stop the preview; its transport remains visible');
assert(kotlinMusic.includes('showsCatalog = artistSearch.isBlank()') && !kotlinMusic.includes('else discoveryContent()'),
  'Android preview owner stays mounted while search only changes visible content');
const detail = read(ios + 'Views/Cart/SubView/MerchandiseDetailView.swift').split('private struct MerchDetailHeroImage:')[1];
assert(detail?.includes('.fit') && !detail.includes('Color.black.opacity'), 'Factual product image must fit and retain its color');
assert(read(android + 'ui/component/MerchProductHero.kt').includes('ContentScale.Fit'), 'Android factual gallery must also fit');
for (const [path, key] of [[ios + 'Views/Cart/SubView/MerchandiseDetailView.swift', 'shop.gallery.generic_color_hint'],
  [android + 'ui/screen/ShopScreen.kt', 'shop_gallery_generic_color_hint']]) {
  assert(read(path).includes(key), 'Missing selected-color imagery needs an honest generic-gallery hint');
}
const cartPolicy = read(android + 'model/catalog/MerchCartSelectionPolicy.kt');
assert(cartPolicy.includes('if (!it.availableForSale)') && cartPolicy.includes('MerchandiseVariantResolver.resolveVariant') &&
  cartPolicy.includes('!access.isStoreOpen || !access.isLoggedIn') && cartPolicy.includes('item.isArchived') &&
  !/Firebase|androidx|AppContainer|AppCartStore|httpsCallable/.test(cartPolicy),
  'Exact preview selection is distinct from SDK-free, revalidated local cart eligibility');
const shopOwner = read(android + 'ui/viewmodel/ShopViewModel.kt');
assert(shopOwner.includes('MerchCartSelectionPolicy.addSelection(') &&
  shopOwner.includes('isStoreOpen = _uiState.value.isStoreOpen') &&
  shopOwner.includes('isLoggedIn = AppContainer.currentUser.value != null'),
  'Cart mutation must recheck current local access, not only a previously composed button flag');
const keys = ['shop.scene.title', 'shop.scene.subtitle', 'shop.scene.featured', 'shop.scene.open',
  'billing.review.filter.title',
  'feedback.state.neutral', 'feedback.state.success', 'feedback.state.warning', 'feedback.state.error', 'feedback.state.loading',
  'home.reminder.form.help', 'home.reminder.form.future', 'home.reminder.form.unconfirmed', 'home.reminder.form.title_limit',
  'chat.connection.connecting', 'chat.connection.unavailable',
  'profile.action.remove_avatar_detail',
  'shop.selection.title', 'shop.selection.color', 'shop.selection.size', 'shop.selection.choose_color',
  'shop.selection.choose_size', 'shop.selection.quantity', 'shop.selection.one_color', 'shop.selection.no_sizes',
  'chat.composer.message', 'chat.composer.send', 'chat.composer.sending', 'chat.composer.too_long',
  'chat.composer.sending_help', 'chat.composer.busy_help', 'chat.composer.ready_help',
  'shop.gallery.generic_color_hint', 'shop.scene.collections', 'video.selection.unavailable.title',
  'video.selection.unavailable.message', 'video.selection.checking.title', 'video.selection.checking.message',
  'music.scene.original', 'music.scene.preview', 'music.player.pause', 'music.player.paused', 'music.player.resume', 'music.player.close',
  'home.cinema.title', 'home.cinema.subtitle', 'home.cinema.eyebrow', 'home.cinema.action.music', 'home.cinema.action.film', 'home.cinema.action.pieces',
  'shop.cart.add.action.add_to_cart', 'shop.cart.add.success.title', 'shop.cart.add.success.detail',
  'shop.cart.add.failure.title', 'shop.cart.add.action.continue', 'shop.cart.add.action.open_cart',
  'shop.cart.add.ready.detail', 'shop.cart.add.quantity_limit', 'shop.cart.add.capacity_limit',
  'shop.cart.add.storage_error', 'shop.cart.add.state_changed'];
for (const lang of ['en', 'de', 'es', 'fr', 'it', 'ja', 'nl', 'pl', 'pt', 'tr']) {
  const swift = read(`${ios}${lang}.lproj/Localizable.strings`);
  const xml = read(`androidApp/src/main/res/${lang === 'en' ? 'values' : `values-${lang}`}/strings.xml`);
  for (const key of keys) {
    const escaped = key.replaceAll('.', '\\.');
    const a = [...swift.matchAll(new RegExp(`"${escaped}" = "([^"\\n]+)";`, 'g'))];
    const b = [...xml.matchAll(new RegExp(`<string name="${key.replaceAll('.', '_')}">([^<\\n]+)</string>`, 'g'))];
    assert(a.length === 1 && b.length === 1 && a[0][1] === b[0][1].replaceAll("\\'", "'")
      .replaceAll('&amp;', '&').replaceAll('&lt;', '<').replaceAll('&gt;', '>'),
      `Scene copy missing, duplicated or unpaired: ${lang}/${key}`);
  }
}
console.log('Experience scenes: 68 paired scene/finish/choice tokens, explicit workspace selection and factual galleries. Not native visual or cost acceptance.');
