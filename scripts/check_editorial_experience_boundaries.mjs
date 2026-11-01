// Targeted source inspection, not rendering, playback, checkout or image/network tests.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const swiftMusic = read('Skydown App/Views/Music/MusicListeningStage.swift');
const androidMusic = read('androidApp/src/main/java/com/nash/skyos/ui/component/MusicListeningStage.kt');
assert(swiftMusic.includes('AppTypography.cinemaEditorialTitle') && androidMusic.includes('SkydownCinemaTokens.editorialTitleSize'), 'Artist focus should use aligned editorial typography');
for (const source of [swiftMusic, androidMusic]) {
  assert(source.includes('SkydownWorldPhoto') && !source.includes('SkydownCinemaFrame'), 'Artist photograph belongs in the world, not a viewfinder card');
  assert(!/playPreview\(|generateContent|repeatForever|infiniteRepeatable/.test(source), 'Artist stage must not start playback or ambient animation');
}
const swiftShop = read('Skydown App/Views/Shop/ShopLandingCuratedModule.swift');
const androidShop = read('androidApp/src/main/java/com/nash/skyos/ui/component/ShopLandingCuratedModule.kt');
for (const source of [swiftShop, androidShop]) {
  assert(source.includes('ShopEditorialArtwork') && source.includes('customImageOverride'), 'Use real catalog artwork and curated override');
  assert(source.includes('onOpenItem'), 'Keep product detail action');
  assert(!/createOrder|startCheckout|httpsCallable|Firestore|privateCosts/.test(source), 'Editorial presentation must not gain order/payment/private-cost authority');
  assert(source.split('\n').length <= 210, 'Keep the catalog presentation focused');
}
assert(androidShop.includes('LazyRow') && androidShop.includes('editorialPicks.take(5)'), 'Artwork shelf must remain bounded and lazy');
const swiftArtwork = read('Skydown App/Views/Shop/ShopEditorialArtwork.swift');
const androidArtwork = read('androidApp/src/main/java/com/nash/skyos/ui/component/ShopEditorialArtwork.kt');
assert(swiftArtwork.includes('scaledToFit()') && androidArtwork.includes('ContentScale.Fit'), 'Product designs must not be cropped in editorial artwork');
assert(!/\.scaledToFill\(|ContentScale.Crop/.test(swiftArtwork + androidArtwork), 'Do not turn fitted products back into crop-filling photography');
console.log('Editorial source contracts: artist focus without autoplay; fitted catalog art, detail-only actions and bounded lazy shelf. Not device, media, commerce or performance acceptance.');
