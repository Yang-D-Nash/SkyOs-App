// Source-only motion boundaries. Not native gesture, frame-time or device acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const swift = read('Skydown App/Utilities/Design/SkydownCinematicArrival.swift');
const kotlin = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownCinematicArrival.kt');
for (const name of ['durationMillis', 'initialScale', 'initialOpacity']) {
  const a = Number(swift.match(new RegExp(`let ${name}[^=\\n]*= ([\\d.]+)`))?.[1]);
  const b = Number(kotlin.match(new RegExp(`val ${name} = ([\\d.]+)f`))?.[1]);
  assert(Number.isFinite(a) && a === b, `Arrival token differs: ${name}`);
}
for (const s of [swift, kotlin]) {
  assert(s.includes('played') && s.includes('permitted') && s.includes('reduceMotion'));
  assert(s.split('\n').length < 90);
  assert(!/repeatForever|infiniteRepeatable|Task\.sleep|delay\(|Firestore|URLSession|httpsCallable|clickable|onTapGesture/.test(s));
}
assert(swift.includes('scenePhase == .active') && swift.includes('!lowPower') && swift.includes('.onDisappear'));
assert(kotlin.includes('rememberArrivalEnergyAllowed()') && kotlin.includes('LaunchedEffect(permitted)') && kotlin.includes('clipToBounds()'));
for (const p of ['Skydown App/Views/SkydownOpeningStage.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/component/SkydownOpeningStage.kt']) {
  const s = read(p);
  assert(s.includes('skydownCinematicArrival()'));
  assert(!/alpha = reveal|\.opacity\(reduceMotion \|\| visible/.test(s), 'Arrival reading plane must not fade out with the image');
}
for (const p of ['Skydown App/Views/Home/HomeCinemaBackdrop.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/screen/HomeCinemaBackdrop.kt']) assert(read(p).includes('skydownCinematicArrival()'));
console.log('Finite photo-only arrival: paired tokens, background/energy gates, bounded zoom, no waiting controls. Source evidence only.');
