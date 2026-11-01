// Source contract only: no animation rendering, profiling, IO or functional acceptance.
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const swift = read('Skydown App/Utilities/Design/SkydownArrivalLight.swift');
const kotlin = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownArrivalLight.kt');
for (const token of ['delayMillis', 'durationMillis', 'edgeWidth', 'peakAlpha', 'topEdgeFraction']) {
  const apple = Number(swift.match(new RegExp(`static let ${token}(?::[^=\\n]+)? = ([\\d.]+)`))?.[1]);
  const android = Number(kotlin.match(new RegExp(`const val ${token} = ([\\d.]+)`))?.[1]);
  if (!Number.isFinite(apple) || apple !== android) throw Error(`Arrival light token mismatch: ${token}`);
}
for (const source of [swift, kotlin]) {
  if (source.split('\n').length > 180 || /repeatForever|infiniteRepeatable|while\s*\(true\)|Timer\.|URLSession|Firebase|httpsCallable/.test(source)) {
    throw Error('Arrival decoration must stay bounded, presentation-only and SDK-free');
  }
}
for (const name of ['accessibilityReduceMotion', 'isLowPowerModeEnabled', 'scenePhase', 'played', 'disablesAnimations', 'Animatable']) {
  if (!swift.includes(name)) throw Error(`Missing Swift motion policy: ${name}`);
}
for (const name of ['rememberSkydownReduceMotion', 'isPowerSaveMode', 'Lifecycle.State.RESUMED', 'played', 'onDispose', 'progress.value']) {
  if (!kotlin.includes(name)) throw Error(`Missing Android motion policy: ${name}`);
}
if (!read('Skydown App/Utilities/Design/BrandSurface.swift').includes('.skydownArrivalLight(shape: capShape, accent: accent, topOnly: immersive)') ||
    !read('androidApp/src/main/java/com/nash/skyos/ui/component/Branding.kt').includes('.skydownArrivalLight(shape = shape, accent = accent, topOnly = immersive)')) {
  throw Error('Shared hero must own the accent, not duplicated screen implementations');
}
console.log('Premium motion: five arrival tokens and targeted lifecycle/source boundaries aligned. Not visual/performance acceptance.');
