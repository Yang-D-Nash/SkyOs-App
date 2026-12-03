// Static contracts only (Hero-Plan Phase 0/1): no native rendering, behavior tests, accounts, network or deploys.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const kotlin = 'androidApp/src/main/java/com/nash/skyos/ui/';
const apple = read(ios + 'Utilities/Design/SkydownHeroTransition.swift');
const google = read(kotlin + 'component/SkydownHeroScope.kt');

// Paired motion tokens: same values on iOS and Android.
const pairs = [
  ['openResponse', 'openResponseSeconds'],
  ['openDampingFraction', 'openDampingRatio'],
  ['dismissDragFraction', 'dismissDragFraction'],
];
for (const [a, g] of pairs) {
  const av = Number(apple.match(new RegExp(`static let ${a}: (?:Double|CGFloat) = ([\\d.]+)`))?.[1]);
  const gv = Number(google.match(new RegExp(`const val ${g} = ([\\d.]+)f`))?.[1]);
  assert(Number.isFinite(av) && av === gv, `Hero token parity: ${a}/${g}`);
}
const closeA = Number(apple.match(/static let closeDuration: Double = ([\d.]+)/)?.[1]) * 1000;
const closeG = Number(google.match(/const val closeDurationMillis = (\d+)/)?.[1]);
assert(Math.round(closeA) === closeG, 'Hero close duration parity');
const fadeA = Number(apple.match(/static let reduceMotionFadeDuration: Double = ([\d.]+)/)?.[1]) * 1000;
const fadeG = Number(google.match(/const val reduceMotionFadeMillis = (\d+)/)?.[1]);
assert(Math.round(fadeA) === fadeG, 'Reduce-motion fade parity');
assert(apple.includes('sourceCornerRadius: CGFloat = SkydownLayout.cardCornerRadius') && google.includes('sourceCornerRadius = 22.dp'),
  'Hero source corners follow the card radius');
// Stiffness derives from the shared response: (2π / response)².
const stiffness = Number(google.match(/const val openStiffness = ([\d.]+)f/)?.[1]);
assert(Math.abs(stiffness - (2 * Math.PI / 0.38) ** 2) < 2, 'Android stiffness matches the 0.38 s response');

// Stable, identical source IDs.
for (const id of ['video.stage.', 'video.hub.hero', 'home.featured.video', 'profile.gallery.', 'merch.gallery', 'ai.visual', 'music.player'])
  assert(apple.includes(id) && google.includes(id), `Shared hero source id: ${id}`);

// Reduce Motion path on both platforms; no loops, no animated blur, no IO.
assert(apple.includes('accessibilityReduceMotion') && /if let id, !reduceMotion/.test(apple), 'iOS: no zoom under Reduce Motion');
assert(google.includes('rememberSkydownReduceMotion()') && google.includes('reduceMotionFadeMillis'), 'Android: fade under Reduce Motion');
for (const source of [apple, google]) {
  assert(!/repeatForever|infiniteRepeatable|Task\.sleep|delay\(|\.blur\(|Modifier\.blur|RenderEffect|https?:|Firebase|Firestore|URLSession/.test(source),
    'Hero layer stays local presentation: no loops, blur, sleeps or IO');
}
// Haptics: light on open, soft on dock.
assert(apple.includes('impact(.light)') && apple.includes('impact(.soft)'), 'iOS hero haptics');
assert(google.includes('SkydownHapticKind.Press') && google.includes('SkydownHapticKind.Selection'), 'Android hero haptics');
// Dismiss: system zoom gesture on iOS, swipe-down on Android (except vertical reel pager).
assert(apple.includes('.navigationTransition(.zoom(sourceID:') && apple.includes('matchedTransitionSource('), 'iOS zoom hero');
assert(google.includes('detectVerticalDragGestures') && google.includes('dragToDismiss'), 'Android swipe-down dismiss');

// Phase 1 wiring: video destinations open from their source and release it on close.
const hub = read(ios + 'Views/Music/VideoHubView.swift');
assert((hub.match(/\.skydownHeroDestination\(heroSourceID, in: heroNamespace\)/g) ?? []).length >= 3, 'iOS video hub destinations');
assert((hub.match(/onDismiss: endHeroMoment/g) ?? []).length >= 3, 'iOS video hub releases the hero source');
assert(hub.includes('SkydownHeroSourceID.videoStage(selectedVideo.id), in: heroNamespace') &&
  hub.includes('SkydownHeroSourceID.videoHubHero, in: heroNamespace'), 'iOS video hub sources');
const home = read(ios + 'Views/Home/HomeView.swift');
assert((home.match(/\.skydownHeroDestination\(heroSourceID, in: heroNamespace\)/g) ?? []).length >= 2 &&
  home.includes('.skydownHeroScope(heroNamespace)'), 'iOS home featured video hero');
assert(read(ios + 'Views/Home/HomeMediaCluster.swift').includes('.skydownHeroSource(SkydownHeroSourceID.homeFeaturedVideo)'));
const googleHub = read(kotlin + 'screen/VideoHubScreen.kt');
assert((googleHub.match(/heroId = heroSourceId,/g) ?? []).length >= 3 &&
  (googleHub.match(/heroSourceId = null/g) ?? []).length >= 3, 'Android video hub dialogs use and release the hero source');
assert(googleHub.includes('SkydownHeroStage(heroStage, dragToDismiss = false)'), 'Reel pager keeps vertical paging');
for (const dialog of ['component/OriginalVideoViewerDialog.kt', 'component/YouTubePlayerDialog.kt']) {
  const source = read(kotlin + dialog);
  assert(source.includes('SkydownHeroStage(heroStage)') && source.includes('onDismissRequest = closeWithHero'),
    `${dialog}: back gesture docks via the hero stage`);
}
assert(read(kotlin + 'screen/HomeScreen.kt').includes('heroId = SkydownHeroSourceId.homeFeaturedVideo'), 'Android home featured video hero');

// Phase 2: photo viewers share their entry source and preserve paging.
const profile = read(ios + 'Views/Profile/ProfileView.swift');
assert(profile.includes('.skydownHeroScope(galleryHeroNamespace)') &&
  profile.includes('.skydownHeroDestination('), 'iOS profile connects the active photo to the fullscreen viewer');
assert(read(ios + 'Views/Profile/ProfileGalleryGrid.swift').includes('.skydownHeroSource(') &&
  read(ios + 'Views/Profile/ProfileGalleryViewer.swift').includes('TabView(selection:'), 'iOS profile photo source and paging');
const profileViewer = read(kotlin + 'component/ProfileImageViewerDialog.kt');
assert(profileViewer.includes('HorizontalPager(') && profileViewer.includes('SkydownHeroStage('),
  'Android profile viewer combines paging and hero dismiss');
const merchDetail = read(ios + 'Views/Cart/SubView/MerchandiseDetailView.swift');
assert(merchDetail.includes('.skydownHeroSource(SkydownHeroSourceID.merchGallery') &&
  merchDetail.includes('.skydownHeroDestination(SkydownHeroSourceID.merchGallery'), 'iOS merch pager shares its source');
assert(read(kotlin + 'component/MerchProductHero.kt').includes('SkydownHeroSourceId.merchGallery') &&
  read(kotlin + 'screen/ShopScreen.kt').includes('onDismissRequest = galleryHero::close'), 'Android merch viewer docks to the pager');
const aiVisual = read(ios + 'Views/AI/AIView.swift');
assert(aiVisual.includes('.skydownHeroSource(SkydownHeroSourceID.aiVisual') &&
  aiVisual.includes('.skydownHeroDestination(SkydownHeroSourceID.aiVisual'), 'iOS generated visual shares its preview source');
const googleAi = read(kotlin + 'screen/AiScreen.kt');
assert(googleAi.includes('.skydownHeroSource(SkydownHeroSourceId.aiVisual') &&
  googleAi.includes('SkydownHeroStage(hero)'), 'Android generated visual shares its preview source');

// Phase 3: expand/collapse preserves the session and transport path.
const applePlayer = read(ios + 'Views/Music/MusicPlayerHero.swift');
const googlePlayer = read(kotlin + 'component/MusicPlayerHero.kt');
assert(applePlayer.includes('skydownHeroSource(SkydownHeroSourceID.musicPlayer') &&
  applePlayer.includes('skydownHeroDestination(SkydownHeroSourceID.musicPlayer') &&
  applePlayer.includes('onDismiss: SkydownHeroFeedback.dock'), 'iOS listening stage docks to its entry');
assert(googlePlayer.includes('skydownHeroSource(SkydownHeroSourceId.musicPlayer') &&
  googlePlayer.includes('SkydownHeroStage(hero)') && googlePlayer.includes('onDismissRequest = hero::close'),
  'Android listening stage docks to its entry');
for (const player of [applePlayer, googlePlayer])
  assert(player.includes('MusicFocusWork(') && !/playPreview\(|\.toggle\(|\.pause\(|\.stop\(|\.clear\(/.test(player),
    'Opening the listening stage does not control playback');
for (const path of ['Views/Music/MusicView.swift', 'Views/Music/MusicActivePreviewBar.swift'])
  assert(read(ios + path).includes('MusicPlayerHero('), 'iOS listening stage entry: ' + path);
for (const path of ['component/ArtistMusicVideoCatalog.kt', 'component/ActiveMusicPreviewTransport.kt'])
  assert(read(kotlin + path).includes('MusicPlayerHero('), 'Android listening stage entry: ' + path);

// Lebendig-Schicht: scroll settle on every shared panel, same values, render-phase only.
const liveA = read(ios + 'Utilities/Design/SkydownLiveScroll.swift');
const liveG = read(kotlin + 'component/SkydownLiveScroll.kt');
for (const [a, g] of [['edgeZone: CGFloat = 120', 'edgeZone = 120.dp'], ['scaleDepth: CGFloat = 0.04', 'scaleDepth = 0.04f'],
  ['fadeDepth: CGFloat = 0.35', 'fadeDepth = 0.35f'], ['rise: CGFloat = 10', 'rise = 10.dp']])
  assert(liveA.includes(a) && liveG.includes(g), `Live scroll parity: ${a}`);
assert(liveA.includes('.visualEffect') && liveA.includes('reduceMotion') && liveG.includes('graphicsLayer') &&
  liveG.includes('rememberSkydownReduceMotion()'), 'Live scroll is render-phase and respects Reduce Motion');
for (const source of [liveA, liveG])
  assert(!/repeatForever|infiniteRepeatable|Task\.sleep|delay\(|blur|withAnimation|animate\w*\(/.test(source), 'Live scroll: no loops, blur or timed animation');
assert(read(ios + 'Utilities/Design/SkydownPanelSurface.swift').includes('surface(content).skydownScrollSettle()') &&
  read(kotlin + 'component/SkydownCard.kt').includes('skydownScrollSettle().then('), 'Shared panels settle on scroll');

// Phase 4 (Shop): product poster → detail, real add-to-cart and order-submission moments only.
const shopView = read(ios + 'Views/Shop/ShopView.swift');
assert(shopView.includes('.skydownHeroSource(SkydownHeroSourceID.shopProduct(') &&
  shopView.includes('.skydownHeroDestination(productHeroSourceID, in: productHeroNamespace)'), 'iOS product hero');
const shopScreen = read(kotlin + 'screen/ShopScreen.kt');
assert(shopScreen.includes('skydownHeroSource(SkydownHeroSourceId.shopProduct(') && shopScreen.includes('SkydownHeroStage(productHero)') &&
  shopScreen.includes('onDismissRequest = productHero::close'), 'Android product hero');
assert(read(ios + 'Views/Shop/MerchCartAddFeedback.swift').includes('if next == .added { SkydownHaptics.notification(.success) }') &&
  shopScreen.includes('if (cartAddState == MerchCartAddState.Added) detailView.performSkydownHaptic(SkydownHapticKind.Success)'),
  'Add-to-cart success is felt only after an actual add');
const cartView = read(ios + 'Views/Cart/CartView.swift');
assert(cartView.includes('if zeroCostHostedCheckout { SkydownHaptics.notification(.success) }') &&
  /if didSubmit \{\s*\/\/[^\n]*\n\s*SkydownHaptics\.notification\(\.success\)/.test(cartView),
  'Order success moment only after accepted submission or server-confirmed zero-cost order, never on payment start');

// Phase 5 (Artists): stage portrait / search card → artist page and back.
const musicView = read(ios + 'Views/Music/MusicView.swift');
assert(musicView.includes('.skydownHeroDestination(artistHeroSourceID, in: artistHeroNamespace)') &&
  (musicView.match(/SkydownHeroSourceID\.artistPortrait\(/g) ?? []).length >= 4, 'iOS artist page hero');
const appRoot = read(kotlin + 'SkydownApp.kt');
assert(appRoot.includes('SkydownHeroStage(artistHero, dragToDismiss = false)') && appRoot.includes('onBack = artistHero::close') &&
  read(kotlin + 'screen/MusicScreen.kt').includes('SkydownHeroSourceId.artistPortrait('), 'Android artist page hero');
console.log('hero moments: ok');
