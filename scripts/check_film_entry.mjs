// Approved direction/source checks. No rendered layout, native gesture or device performance proof.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const hash = p => createHash('sha256').update(readFileSync(new URL(`../${p}`, import.meta.url))).digest('hex');
const swift = read('Skydown App/Views/Home/HomeHero.swift');
const kotlin = read('androidApp/src/main/java/com/nash/skyos/ui/screen/HomeScreen.kt');
assert(swift.includes('home.cinema.title') && kotlin.includes('home_cinema_title'), 'Wire the approved brand narrative');
assert(swift.includes('imageURL: screenHeaderSettingsStore.settings.resolvedHomeImageURL,') &&
  kotlin.includes('imageUrl = screenHeaderSettings.homeImageUrl.takeIf'), 'Only explicit campaign images override the original scene; no tiny track-artwork fallback');
for (const code of [swift, kotlin]) assert(code.includes('home.music.open'), 'Keep the real primary music destination');
const homeRoot = read('Skydown App/Views/Home/HomeView.swift');
const nativeAccess = read('Skydown App/Views/Home/HomeComposition.swift');
const androidAccess = read('androidApp/src/main/java/com/nash/skyos/ui/screen/HomeCompositionSections.kt');
assert(homeRoot.includes('HomeDestinationAccess(') && homeRoot.includes('onOpenShop: onOpenShop ?? onOpenCart') &&
  nativeAccess.includes('HomeDestinationButton(') &&
  nativeAccess.includes('id: "shop", colorScheme: colorScheme, compact: compact, action: onOpenShop') &&
  kotlin.includes('HomeDestinationAccess(') && kotlin.includes('onOpenPieces = onOpenShop ?: onOpenCart') &&
  androidAccess.includes('Icons.Default.Checkroom, onOpenPieces'), 'Shop remains reachable through the compact destination access, not a duplicated hero row');
const nativeDestination = read('Skydown App/Views/Home/HomeDestinationButton.swift');
const androidDestination = read('androidApp/src/main/java/com/nash/skyos/ui/screen/HomeDestinationButton.kt');
assert(nativeDestination.includes('Button(action: action)') &&
  nativeDestination.includes('accessibilityIdentifier("home.destination.\\(id)")') &&
  androidDestination.includes('TextButton(onClick = onClick'),
  'Extracted destination leaves preserve actual callbacks and native destination identity');
assert(read('Skydown App/Views/Home/HomeView.swift').includes('.padding(.horizontal, -layout.horizontalPadding)') &&
  kotlin.includes('modifier = Modifier.homeCinemaBleed()'), 'Entry must actually extend to the content edges');
for (const path of ['Skydown App/Views/Home/HomeCinemaBackdrop.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/screen/HomeCinemaBackdrop.kt']) {
  const code = read(path);
  assert(!/repeatForever|infiniteRepeatable|Timer|Firestore|createSkydownMediaPlayer|URLSession/.test(code), 'Backdrop cannot add polling, player or SDK ownership');
  for (const opacity of ['0.55', '0.10', '0.82', '0.96']) assert(code.includes(opacity), 'Keep the paired top/bottom text-protection scrim');
  assert(code.includes('HomeCinemaLightTokens.readingKnee') && code.includes('HomeCinemaLightTokens.readingInk'),
    'An authored exposure knee replaces the old early opaque wash');
}
assert(hash('Skydown App/Assets.xcassets/SkydownCollectiveHome.imageset/collective-home.jpg') ===
  hash('androidApp/src/main/res/drawable-nodpi/skydown_collective_home.jpg'), 'Same original photograph on both platforms');
const nativeLight = read('Skydown App/Views/Home/HomeCinemaBackdrop.swift');
const androidLight = read('androidApp/src/main/java/com/nash/skyos/ui/screen/HomeCinemaBackdrop.kt');
for (const token of ['warmX', 'warmY', 'coolX', 'coolY', 'radiusScale', 'warmOpacity', 'coolOpacity', 'pressedWarmOpacity', 'pressedCoolOpacity', 'readingKnee', 'readingInk']) {
  const a = Number(nativeLight.match(new RegExp(`static let ${token}[^=\\n]*= (\\d+(?:\\.\\d+)?)`))?.[1]);
  const b = Number(androidLight.match(new RegExp(`val ${token} = (\\d+(?:\\.\\d+)?)`))?.[1]);
  assert(Number.isFinite(a) && a === b, `Paired directional-light token: ${token}`);
}
assert(androidLight.includes('drawWithCache') && nativeLight.includes('RadialGradient'),
  'Use native bounded light fields, not an animated media layer');
assert(hash('Skydown App/Resources/Fonts/Syne-ExtraBold.ttf') ===
  hash('androidApp/src/main/res/font/syne_extrabold.ttf'), 'Same actual poster font on both platforms');
const nativeFinish = read('Skydown App/Views/Home/HomeCinemaActionIndicator.swift');
const androidFinish = read('androidApp/src/main/java/com/nash/skyos/ui/screen/HomeCinemaActionIndicator.kt');
assert(nativeFinish.includes('environment(\\.homeCinemaPressed, configuration.isPressed)') &&
  nativeLight.includes('@Environment(\\.homeCinemaPressed)') &&
  read('androidApp/src/main/java/com/nash/skyos/ui/screen/HomeOpeningScene.kt').includes('pressed = pressed'),
  'Native poster press drives only presentation');
assert(nativeFinish.includes('timingCurve(0.17, 0.92, 0.26, 1') &&
  androidFinish.includes('CubicBezierEasing(0.17f, 0.92f, 0.26f, 1f)'), 'Paired cinema response curve');
for (const token of ['indicatorSize', 'iconSize', 'restingShadow', 'pressedShadow', 'restingOffset',
  'pressedOffset', 'arrowTravel', 'bridgeHeight', 'titleShadow', 'pressSeconds']) {
  const a = Number(nativeFinish.match(new RegExp(`static let ${token}[^=\\n]*= (\\d+(?:\\.\\d+)?)`))?.[1]);
  const b = Number(androidFinish.match(new RegExp(`val ${token} = (\\d+(?:\\.\\d+)?)`))?.[1]);
  assert(Number.isFinite(a) && a === b, `Paired film-finish token: ${token}`);
}
for (const source of [nativeFinish, androidFinish]) {
  assert(!/repeatForever|infiniteRepeatable|Timer|Firestore|httpsCallable|onTapGesture|\.clickable\(/.test(source),
    'Material leaf borrows native press; no extra gesture/IO/ambient loop');
}
assert(nativeFinish.includes('accessibilityReduceTransparency') && nativeFinish.includes('accessibilityReduceMotion') &&
  androidFinish.includes('rememberSkydownReduceMotion()'), 'Respect applicable accessibility settings');
assert(swift.includes('HomeCinemaActionIndicator(') && swift.includes('.buttonStyle(HomeCinemaActionStyle())') &&
  kotlin.includes('HomeCinemaActionIndicator(cinemaActionInteraction)') && kotlin.includes('interactionSource = cinemaActionInteraction'),
  'The material feedback must follow the actual primary native button');
assert(!read('androidApp/src/main/java/com/nash/skyos/ui/screen/HomeOpeningScene.kt').includes('.skydownPressable(') &&
  read('Skydown App/Views/Home/HomeOpeningScene.swift').includes('HomeCinemaPosterStyle()'), 'Do not shrink/translate the whole photograph on touch');
console.log('Film entry contract: original motif/font, protected full-width photo, real actions and ten paired finish tokens. Not native visual/performance acceptance.');
