// Targeted source contract, not rendering, contrast measurement or runtime acceptance.
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const swift = read('Skydown App/Utilities/Design/SkydownCinema.swift');
const kotlin = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownCinema.kt');
const tokens = ['imageBreathingRoom', 'accessibleBreathingRoom', 'topInk', 'middleInk',
  'bottomInk', 'lightEdge',
  'openingMinHeight', 'openingAccessibleMinHeight', 'openingImageRoom', 'openingAccessibleImageRoom',
  'editorialTitleSize', 'worldPhotoHeight', 'worldPhotoAccessibleHeight',
  'heroPhotoHeight', 'heroPhotoAccessibleHeight', 'heroImageRoom', 'heroAccessibleImageRoom', 'heroTitleSize',
  'photoTopFull', 'photoFadeStart', 'photoBottomClear', 'photoSideFull', 'photoInk', 'photoWorldLight',
  'photoVerticalAnchor', 'worldStagePadding', 'worldStageSpacing', 'worldLogoWidth', 'worldLogoHeight', 'horizonLength', 'horizonHeight',
  'portraitPhotoHeight', 'portraitPhotoAccessibleHeight', 'portraitReadingTop', 'portraitAccessibleReadingTop',
  ...['release', 'artist', 'portrait', 'film'].flatMap(role => ['Anchor', 'FadeStart', 'BottomClear', 'SideFull'].map(field => `${role}Photo${field}`))];
const values = {};
for (const token of tokens) {
  const apple = Number(swift.match(new RegExp(`let ${token}: [\\w]+ = ([\\d.]+)`))?.[1]);
  const android = Number(kotlin.match(new RegExp(`val ${token} = ([\\d.]+)f`))?.[1]);
  if (!Number.isFinite(apple) || apple !== android) throw new Error(`Cinema token mismatch: ${token}`);
  values[token] = apple;
}
if (!(0 < values.photoTopFull && values.photoTopFull < values.photoFadeStart &&
    values.photoFadeStart < values.photoBottomClear && values.photoBottomClear < 1 &&
    0 < values.photoSideFull && values.photoSideFull < 0.5)) throw new Error('Invalid photo feather geometry');
for (const mode of ['', 'Accessible']) {
  const titleStart = values.worldStagePadding + values[`opening${mode}ImageRoom`] +
    values.worldLogoHeight + 2 * values.worldStageSpacing;
  const photoClear = values[`worldPhoto${mode}Height`] * values.photoBottomClear;
  if (!(titleStart > photoClear)) throw new Error(`Photo must clear before the reading axis: ${mode || 'default'}`);
}
for (const mode of ['', 'Accessible']) {
  const titleStart = values.worldStagePadding + values[`hero${mode}ImageRoom`] +
    values.worldLogoHeight + 2 * values.worldStageSpacing;
  if (!(titleStart > values[`heroPhoto${mode}Height`] * values.photoBottomClear))
    throw new Error(`Hero photo must clear before the reading axis: ${mode || 'default'}`);
}
for (const file of ['Skydown App/Views/Music/VideoHubView.swift']) {
  if (!read(file).includes('cinematic: true')) throw new Error(`Missing cinema opt-in: ${file}`);
}
for (const file of ['VideoHubScreen.kt']) {
  if (!read(`androidApp/src/main/java/com/nash/skyos/ui/screen/${file}`).includes('cinematic = true'))
    throw new Error(`Missing cinema opt-in: ${file}`);
}
for (const file of ['Skydown App/Views/Music/MusicListeningStage.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/component/MusicListeningStage.kt']) {
  if (!read(file).includes('SkydownWorldPhoto')) throw new Error(`Missing world photograph: ${file}`);
}
for (const file of ['Skydown App/Views/SkydownOpeningStage.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/component/SkydownOpeningStage.kt']) {
  const stage = read(file);
  for (const token of ['openingMinHeight', 'openingAccessibleMinHeight', 'openingImageRoom',
    'openingAccessibleImageRoom', 'editorialTitleSize']) {
    // Swift typography owns the title token; the leaf consumes that named type style.
    if (token === 'editorialTitleSize' && file.endsWith('.swift')) continue;
    if (!stage.includes(`SkydownCinemaTokens.${token}`)) throw new Error(`Missing opening token ${token}: ${file}`);
  }
  if (!stage.includes('SkydownWorldPhoto') || !stage.includes('skydownCinematicArrival()'))
    throw new Error(`Missing contrast/motion policy: ${file}`);
  if (/Rounded(Rectangle|CornerShape)|clipShape|\.clip\(|\.background\(Color\.Black/.test(stage))
    throw new Error(`Opening must dissolve into its parent, not clip to a card: ${file}`);
  if (/URLSession|AsyncImage|rememberAsyncImagePainter|infiniteRepeatable|Task\.sleep/.test(stage))
    throw new Error(`Opening must remain local and finite: ${file}`);
  if (stage.split('\n').length > 100) throw new Error(`Opening leaf exceeds presentation budget: ${file}`);
}
const openingTokens = read('Skydown App/Views/Home/HomeOpeningScene.swift');
const markHeight = Number(openingTokens.match(/static let markHeight: CGFloat = ([\d.]+)/)?.[1]);
const accessibleInset = Number(openingTokens.match(/static let accessibleReadingInset: CGFloat = ([\d.]+)/)?.[1]);
if (!(markHeight / 2 < accessibleInset)) throw new Error('Signature light must clear the accessible reading axis');
for (const file of ['Skydown App/Views/Home/HomeOpeningScene.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/screen/HomeOpeningScene.kt']) {
  if (!read(file).includes('HomeBrandSignature(')) throw new Error(`Missing finite signature integration: ${file}`);
}
for (const file of ['Skydown App/Utilities/Design/SkydownWorldHeroStage.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/component/SkydownWorldHeroStage.kt']) {
  const home = read(file);
  // Owner 03.12.: Welt-Hero größer und kinoreif → eigene Hero-Geometrie statt der Bühnenwerte.
  for (const token of ['heroPhotoHeight', 'heroPhotoAccessibleHeight', 'worldStagePadding', 'worldStageSpacing',
    'heroImageRoom', 'heroAccessibleImageRoom', 'worldLogoWidth', 'worldLogoHeight', 'heroTitleSize']) {
    if (!home.includes(`SkydownCinemaTokens.${token}`)) throw new Error(`Missing Home geometry ${token}: ${file}`);
  }
  if (!home.includes('SkydownWorldPhoto') || !home.includes('footer') || !home.includes('onSurface'))
    throw new Error(`Home must preserve independent foreground actions: ${file}`);
  if (/Rounded(Rectangle|CornerShape)|clipShape|\.clip\(|skydownArrivalLight|\.shadow\(|\.border\(/.test(home))
    throw new Error(`Home must not gain a panel boundary: ${file}`);
  if (home.split('\n').length > 170) throw new Error(`Home stage exceeds presentation budget: ${file}`);
}
for (const file of ['Skydown App/Utilities/Design/SkydownWorldPhoto.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/component/SkydownWorldPhoto.kt']) {
  const photo = read(file);
  const direction = read(file.endsWith('.swift') ? 'Skydown App/Utilities/Design/SkydownPhotoArtDirection.swift'
    : 'androidApp/src/main/java/com/nash/skyos/ui/component/SkydownPhotoArtDirection.kt');
  for (const token of ['photoTopFull', 'photoFadeStart', 'photoBottomClear', 'photoSideFull',
    'photoInk', 'photoWorldLight', 'photoVerticalAnchor']) {
    if (!(photo + direction).includes(`SkydownCinemaTokens.${token}`)) throw new Error(`Missing dissolve token ${token}: ${file}`);
  }
  if (/SkydownScreenBackground|SkydownAtmosphereBackdrop|skydownAtmosphereBackground|\.blur\(|repeatForever|infiniteRepeatable|Timer\./.test(photo))
    throw new Error(`Photo must reveal the real parent world, without a new room/renderer loop: ${file}`);
  if (photo.split('\n').length > 120) throw new Error(`Photo decoration exceeds presentation budget: ${file}`);
}
for (const role of ['release', 'artist', 'portrait', 'film']) {
  const fade = values[`${role}PhotoFadeStart`], clear = values[`${role}PhotoBottomClear`];
  assertArt(0 < values.photoTopFull && values.photoTopFull < fade && fade < clear && clear < 1, role);
  assertArt(values[`${role}PhotoAnchor`] >= 0 && values[`${role}PhotoAnchor`] <= 1, role);
  assertArt(values[`${role}PhotoSideFull`] > 0 && values[`${role}PhotoSideFull`] < .5, role);
  const stages = role === 'portrait'
    ? [[values.portraitPhotoHeight, values.portraitReadingTop],
      [values.portraitPhotoAccessibleHeight, values.portraitAccessibleReadingTop]]
    : [[values.worldPhotoHeight, role === 'artist' ? 160 : 248],
      [values.worldPhotoAccessibleHeight, role === 'artist' ? 96 : 200]];
  for (const [height, reading] of stages) {
    const y = reading / height;
    const alpha = y >= clear ? 0 : y >= fade ? (clear - y) / (clear - fade) : 1;
    assertArt(alpha <= .251, `${role} reading tail`);
  }
}
function assertArt(condition, role) {
  if (!condition) throw new Error(`Invalid bounded photo art direction: ${role}`);
}
if (!read('Skydown App/Utilities/Design/SkydownWorldPhoto.swift').includes('.mask {') ||
    !read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownWorldPhoto.kt').includes('BlendMode.DstIn'))
  throw new Error('Both photo renderers must alpha-feather their local light with the image');
for (const file of ['Skydown App/Views/SkydownLaunchArrivalView.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/component/LaunchArrivalScreen.kt']) {
  if (!read(file).includes('SkydownOpeningStage(')) throw new Error(`Opening stage not wired: ${file}`);
}
if (!read('Skydown App/Views/Home/HomeHero.swift').includes('HomeOpeningScene(') ||
    !read('androidApp/src/main/java/com/nash/skyos/ui/screen/HomeScreen.kt').includes('HomeOpeningScene(') ||
    !read('Skydown App/Views/Home/HomeOpeningScene.swift').includes('AppTypography.cinemaEntryTitle') ||
    !read('androidApp/src/main/java/com/nash/skyos/ui/screen/HomeOpeningScene.kt').includes('R.font.sky_bodoni_display_bold'))
  throw new Error('Home must use its dedicated, paired editorial cinema scene');
for (const file of ['Skydown App/Views/Music/ZweizweiTabView.swift',
  'Skydown App/Views/Music/VideoHubView.swift']) {
  if (!read(file).includes('blendsWithWorld: true')) throw new Error(`Missing photo hero opt-in: ${file}`);
}
if (!read('Skydown App/Views/Music/ArtistPageView.swift').includes('ArtistPageWorldHero(') ||
    !read('Skydown App/Views/Music/ArtistPageWorldHero.swift').includes('SkydownWorldPhoto(') ||
    !read('Skydown App/Views/Music/ArtistPageView.swift').includes('StudioWorldStage(') ||
    !read('Skydown App/Views/Music/StudioWorldStage.swift').includes('SkydownWorldPhoto('))
  throw new Error('Artist and Studio must retain their actual world-blended photograph renderers');
if (!read('androidApp/src/main/java/com/nash/skyos/ui/screen/MusicScreen.kt').includes('MusicListeningStage(') ||
    !read('androidApp/src/main/java/com/nash/skyos/ui/component/MusicListeningStage.kt').includes('SkydownWorldPhoto('))
  throw new Error('Music must retain its actual listening-stage photograph, not an unused legacy hero');
for (const file of ['VideoHubScreen.kt', 'NicmaHubUi.kt']) {
  if (!read(`androidApp/src/main/java/com/nash/skyos/ui/screen/${file}`).includes('blendsWithWorld = true'))
    throw new Error(`Missing Compose photo hero opt-in: ${file}`);
}
for (const [root, leaf] of [
  ['Skydown App/Views/Shop/ShopView.swift', 'Skydown App/Views/Shop/ShopCollectionOpeningHeader.swift'],
  ['androidApp/src/main/java/com/nash/skyos/ui/screen/ShopScreen.kt', 'androidApp/src/main/java/com/nash/skyos/ui/component/ShopCollectionOpeningHeader.kt'],
]) {
  if (!read(root).includes('ShopCollectionOpeningHeader(') || !read(leaf).includes('SkydownWorldPhoto'))
    throw new Error('Collection opening must retain optional world-blended campaign imagery');
}
for (const file of ['Skydown App/Views/Music/ArtistPageWorldHero.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/screen/ArtistPageWorldHero.kt']) {
  const artist = read(file);
  if (!artist.includes('SkydownWorldPhoto') || !artist.includes('Avatar') || !/editorial/i.test(artist))
    throw new Error(`Artist must preserve separate identity and world image: ${file}`);
  if (artist.split('\n').length > 240) throw new Error(`Artist presentation exceeds focused budget: ${file}`);
}
for (const file of ['Skydown App/Views/Profile/ProfileView.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/screen/ProfileScreen.kt']) {
  const profile = read(file);
  if (!profile.includes('SkydownWorldPhoto') || !profile.includes('SkydownCinemaTokens.photoBottomClear'))
    throw new Error(`Profile must separate image fade and identity reading: ${file}`);
}
const swiftPhoto = read('Skydown App/Utilities/Design/SkydownWorldPhoto.swift');
const androidPhoto = read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownWorldPhoto.kt');
if (!swiftPhoto.includes('world.palette(for: colorScheme)') || !androidPhoto.includes('world.palette('))
  throw new Error('Photo light must inherit the actual screen world, not always Home');
if (!swiftPhoto.includes('feathered(image, size: geometry.size)') || !androidPhoto.includes('if (hasArtwork)'))
  throw new Error('Missing media must not leave a substitute ink/light patch');
if (read('Skydown App/Utilities/Design/SkydownWorldHeroStage.swift').includes('marks.first ??') ||
    read('androidApp/src/main/java/com/nash/skyos/ui/component/SkydownWorldHeroStage.kt').includes('?: BrandArtwork.Skydown'))
  throw new Error('An empty mark selection must not fabricate another brand');
console.log(`Cinema source contract: ${tokens.length} tokens, opening/Home/music/video/artist/studio/shop/profile wiring aligned. Not visual/performance acceptance.`);
