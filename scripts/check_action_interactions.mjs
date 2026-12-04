// Targeted presentation/source contracts, not native layout, gesture or accessibility acceptance.
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const swiftPolicy = read('Skydown App/Utilities/Design/SkydownActionPhase.swift');
const kotlinPolicy = read('androidApp/src/main/java/com/nash/skyos/ui/model/SkydownActionPhase.kt');
const kotlinTokens = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownActionTokens.kt');
for (const token of ['minimumTarget', 'indicatorSize', 'contentSpacing', 'horizontalPadding',
  'cornerRadius', 'standardVerticalPadding', 'pressedScale', 'pressedTravel', 'restingElevation', 'pressedElevation']) {
  const swift = Number(swiftPolicy.match(new RegExp(`static let ${token}[^=\\n]*= ([\\d.]+)`))?.[1]);
  const kotlin = Number(kotlinTokens.match(new RegExp(`val ${token} = (\\d+(?:\\.\\d+)?)`))?.[1]);
  if (!Number.isFinite(swift) || swift !== kotlin) throw Error(`Action token differs: ${token}`);
}
for (const policy of [swiftPolicy, kotlinPolicy]) {
  if (policy.split('\n').length > 70 || /Firebase|URLSession|httpsCallable|androidx\.compose|SwiftUI/.test(policy)) {
    throw Error('Action phase/contrast policy must remain SDK-free and focused');
  }
  for (const required of ['canActivate', 'preservesIntentAppearance', 'isLoading', 'labelUsesWhite']) {
    if (!policy.includes(required)) throw Error(`Missing presentation phase contract: ${required}`);
  }
}
const ios = read('Skydown App/Utilities/Design/SkydownBrandActionButton.swift')
  .split('struct SkydownPremiumIconAction:')[0];
const android = read('androidApp/src/main/java/com/nash/skyos/ui/component/Branding.kt')
  .split('fun BrandActionButton(')[1].split('fun BrandPill(')[0];
for (const code of [ios, android]) {
  for (const required of ['SkydownActionPhase', 'canActivate', 'minimumTarget', 'indicatorSize', 'contentSpacing']) {
    if (!code.includes(required)) throw Error(`Missing shared CTA presentation contract: ${required}`);
  }
  if (/repeatForever|infiniteRepeatable|onLongPressGesture|delay\(|Task\.sleep|URLSession|httpsCallable/.test(code)) {
    throw Error('CTA presentation must not add idle loops, input delay, replacement gestures or IO');
  }
}
for (const [code, required] of [[ios, 'guard phase.canActivate'], [ios, '.disabled(!phase.canActivate)'],
  [ios, 'common.action_busy'], [ios, 'Color.clear'], [ios, 'SkydownBrandActionChrome'],
  [android, 'enabled = phase.canActivate'], [android, 'stateDescription = busyDescription'],
  [android, 'LiveRegionMode.Polite'], [android, 'common_action_busy'], [android, 'clearAndSetSemantics'],
  [android, 'TextAlign.Center'], [android, 'Spacer(Modifier.size(SkydownActionTokens.indicatorSize))']]) {
  if (!code.includes(required)) throw Error(`Missing native CTA detail: ${required}`);
}
if (!android.includes('pressedAlpha = 1f') || android.includes('pressOverlay')) {
  throw Error('Measured CTA fill/label colors must remain opaque and unchanged when pressed');
}
const chrome = read('Skydown App/Utilities/Design/SkydownBrandActionChrome.swift');
const motion = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownMotion.kt');
// Stand 2026/27: Druck als gepaarte Feder statt Zeitkurve (iOS response 0,16 / Dämpfung 0,86 = Android).
const swiftMotion = read('Skydown App/Utilities/Design/SkydownLayout.swift');
if (!motion.includes('fun <T> skydownPressTween()') || !motion.includes('dampingRatio = 0.86f') ||
    !motion.includes('stiffness = skydownStiffness(160)') ||
    !swiftMotion.includes('pressInteraction = Animation.spring(response: 0.16, dampingFraction: 0.86)') ||
    !android.includes('skydownPressTween()') ||
    !read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownCard.kt').includes('skydownPressTween()') ||
    !read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownPremiumControls.kt').includes('skydownPressTween()')) {
  throw Error('Shared press feedback must retain its paired press spring and component wiring');
}
for (const required of ['accessibilityReduceMotion', 'isEnabled', 'configuration.isPressed',
  'pressedElevation', 'restingElevation', 'labelUsesWhite', 'CGColorSpace.sRGB']) {
  if (!chrome.includes(required)) throw Error(`Missing native material contract: ${required}`);
}
if (chrome.split('\n').length > 150 || /repeatForever|URLSession|httpsCallable/.test(chrome)) {
  throw Error('CTA material must remain a focused native presentation helper');
}
const selector = read('Skydown App/Views/Music/MusicArtistSelector.swift');
const rail = read('androidApp/src/main/java/com/nash/skyos/ui/component/MusicArtistRail.kt');
if (selector.includes('guard !isSelected') || rail.includes('if (!chosen) onSelect') ||
    !selector.includes('.buttonStyle(SkydownTactileButtonStyle())') || !rail.includes('onClick = { onSelect(artist) }')) {
  throw Error('An already selected artist must still reach the feature-owned refocus action');
}
for (const lang of ['en', 'de', 'es', 'fr', 'it', 'ja', 'nl', 'pl', 'pt', 'tr']) {
  const swift = read(`Skydown App/${lang}.lproj/Localizable.strings`);
  const kotlin = read(`androidApp/src/main/res/${lang === 'en' ? 'values' : `values-${lang}`}/strings.xml`);
  const left = [...swift.matchAll(/"common\.action_busy" = "([^"\n]+)";/g)];
  const right = [...kotlin.matchAll(/<string name="common_action_busy">([^<\n]+)<\/string>/g)];
  if (left.length !== 1 || right.length !== 1 || left[0][1] !== right[0][1]) {
    throw Error(`Busy accessibility text missing, duplicated or unpaired: ${lang}`);
  }
}
console.log('Action source contracts: paired geometry, native gates/material, busy semantics and artist refocus. Not native visual/gesture acceptance.');
