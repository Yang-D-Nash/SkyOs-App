// Targeted source inspection, not rendering, playback, checkout or image/network tests.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const swiftMusic = read('Skydown App/Views/Music/MusicListeningStage.swift');
const androidMusic = read('androidApp/src/main/java/com/nash/skyos/ui/component/MusicListeningStage.kt');
assert(swiftMusic.includes('AppTypography.cinemaEditorialTitle') && androidMusic.includes('SkydownCinemaEditorialTextStyle') &&
  read('androidApp/src/main/java/com/nash/skyos/ui/theme/Type.kt').includes('fontSize = SkydownCinemaTokens.editorialTitleSize.sp'),
  'Artist focus should use the shared editorial typography role and cinema title token');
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
const swiftThumbnail = read('Skydown App/Views/Music/SubView/MusicSharedComponents.swift').split('struct MusicArtistDiscoveryCard:')[0];
const androidThumbnail = read('androidApp/src/main/java/com/nash/skyos/ui/component/MusicArtworkThumbnail.kt');
for (const source of [swiftArtwork, androidArtwork, swiftThumbnail, androidThumbnail]) {
  assert(/reduceMotion|ReduceMotion/.test(source), 'Artwork loading must honor reduced motion');
  assert(/ProgressView|CircularProgressIndicator/.test(source) && /hourglass|HourglassEmpty/.test(source),
    'Artwork requires real loading and a static reduced-motion alternative');
  assert(!/Firebase|URLSession|httpsCallable|createOrder|startCheckout|repeatForever|infiniteRepeatable/.test(source),
    'Artwork must not own feature IO, checkout authority or idle animation');
}
assert(swiftThumbnail.includes('case .empty:') && swiftThumbnail.includes('placeholder(loading: true)') &&
  swiftThumbnail.includes('default:') && androidThumbnail.includes('onLoading = { loading = true; ready = false }') &&
  androidThumbnail.includes('onError = { loading = false; ready = false }'), 'Loading must differ from absent/failed artwork');
assert(androidThumbnail.includes('key(image)') && !androidThumbnail.includes('SubcomposeAsyncImage'),
  'Lazy music artwork keeps image-scoped callbacks without per-item subcomposition');
for (const leaf of ['MusicArtistRail', 'MusicVideoThumbnail', 'MusicPreviewSongRow', 'MusicFocusWork']) {
  assert(read(`androidApp/src/main/java/com/nash/skyos/ui/component/${leaf}.kt`).includes('MusicArtworkThumbnail('),
    `Keep shared artwork states wired in ${leaf}`);
}
console.log('Editorial source contracts: artist focus without autoplay; fitted catalog art, detail-only actions and bounded lazy shelf. Not device, media, commerce or performance acceptance.');
