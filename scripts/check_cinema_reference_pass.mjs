// Static presentation wiring, not screenshot, contrast, frame-time or native acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
for (const [a, b] of [
  ['Skydown App/Views/SkydownOpeningStage.swift', 'androidApp/src/main/java/com/nash/skyos/ui/component/SkydownOpeningStage.kt'],
  ['Skydown App/Views/Home/HomeOpeningScene.swift', 'androidApp/src/main/java/com/nash/skyos/ui/screen/HomeOpeningScene.kt'],
  ['Skydown App/Views/Music/MusicListeningStage.swift', 'androidApp/src/main/java/com/nash/skyos/ui/component/MusicListeningStage.kt'],
  ['Skydown App/Views/Music/ArtistPageWorldHero.swift', 'androidApp/src/main/java/com/nash/skyos/ui/screen/ArtistPageWorldHero.kt'],
  ['Skydown App/Utilities/Design/SkydownWorldHeroStage.swift', 'androidApp/src/main/java/com/nash/skyos/ui/component/SkydownWorldHeroStage.kt'],
]) for (const p of [a, b]) assert(read(p).includes('SkydownCinemaHorizon('), `Missing shared scene seam: ${p}`);
const swift = read('Skydown App/Utilities/Design/SkydownCinema.swift');
const kotlin = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownCinema.kt');
const nativeSeam = swift.slice(swift.indexOf('struct SkydownCinemaHorizon'), swift.indexOf('/// Static viewfinder'));
const composeSeam = kotlin.slice(kotlin.indexOf('fun SkydownCinemaHorizon'), kotlin.indexOf('fun SkydownCinemaFrame'));
assert(nativeSeam.includes('accessibilityHidden(true)') && nativeSeam.includes('allowsHitTesting(false)'));
assert(composeSeam.includes('clearAndSetSemantics {}'));
for (const s of [nativeSeam, composeSeam]) assert(!/Timer|repeatForever|infiniteRepeatable|Firestore|URLSession|clickable|onTapGesture/.test(s));
assert(read('Skydown App/de.lproj/Localizable.strings').includes('"home.cinema.title" = "WENN DER\\nHIMMEL FÄLLT.";'));
assert(read('androidApp/src/main/res/values-de/strings.xml').includes('WENN DER\\nHIMMEL FÄLLT.'));
console.log('Reference cinema presentation: five paired seams, decorative semantics and compact German headline. Not visual or runtime acceptance.');
