// Targeted source regression checks only, no live reads or deletion.
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
for (const file of ['Skydown App/Views/Home/HomeUtilityRow.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/screen/HomeScreen.kt']) {
  const source = read(file);
  if (source.includes('zweizweiPage') || !source.includes('https://www.instagram.com/zweizwei_music/'))
    throw new Error(`Brand social link depends on an artist page: ${file}`);
}
for (const file of ['Skydown App/ViewModels/Music/VideoHubPublicConfig.swift',
  'androidApp/src/main/java/com/nash/skyos/ui/model/VideoHubPublicConfig.kt']) {
  const source = read(file);
  for (const token of ['belongsToMainRoster', '4sFriYUii2u4qQo6KWVnMj', '1i8NrvRczqOFEdQu9il9iO',
    'https://www.youtube.com/watch?v=TcnT2JK77OQ']) {
    if (!source.includes(token)) throw new Error(`Owner-confirmed artist placement/link missing: ${file}`);
  }
}
const swift = read('Skydown App/Services/AI/AIConversationSyncService.swift');
const kotlin = read('androidApp/src/main/java/com/nash/skyos/data/AiConversationSyncRepository.kt');
if (!swift.includes('.limit(to: 200)') || !swift.includes('guard drained else') ||
    !kotlin.includes('.limit(200).get(Source.SERVER)') || !kotlin.includes('check(drained)') ||
    !kotlin.includes('assertDeletionAccount(userId)')) throw new Error('Bounded, account-checked history deletion removed');
// Studio is a distinct service destination, not a footer after the artist's media.
const iosMusic = read('Skydown App/Views/Music/MusicView.swift');
const androidMusic = read('androidApp/src/main/java/com/nash/skyos/ui/screen/MusicScreen.kt');
const iosStudio = iosMusic.indexOf('.accessibilityIdentifier("music.studio.open")');
const androidStudioEntry = read('androidApp/src/main/java/com/nash/skyos/ui/screen/StudioWorldStage.kt');
const androidStudio = androidMusic.indexOf('StudioCatalogEntry(onClick = open)');
if (iosStudio < 0 || iosMusic.indexOf('studioServiceEntry(onOpenStudio)') < 0 ||
    iosMusic.indexOf('studioServiceEntry(onOpenStudio)') > iosMusic.indexOf('musicMasthead') ||
    androidStudio < 0 || androidStudio > androidMusic.indexOf('com.nash.skyos.ui.component.ArtistMusicVideoCatalog(') ||
    (iosMusic.match(/music\.studio\.open/g) ?? []).length !== 1 ||
    (androidStudioEntry.match(/music\.studio\.open/g) ?? []).length !== 1) {
  throw new Error('Studio entry must remain once, above the artist/listening catalog on both platforms.');
}
if (!iosMusic.includes('Button(action: action)') || !iosMusic.includes('SkydownTactileButtonStyle()') ||
    !androidStudioEntry.includes('stringResource(R.string.music_hub_studio_title)') || !androidStudioEntry.includes('Surface(onClick = onClick')) {
  throw new Error('Keep the real Studio action and a short localized label.');
}
// NICMA joins the catalog but must reuse its separate Nicma document, not a ZweiZwei draft.
const iosCatalog = read('Skydown App/Views/Music/SubView/MusicSharedComponents.swift');
const androidCatalog = read('androidApp/src/main/java/com/nash/skyos/ui/model/MusicArtistCatalog.kt');
const iosRoster = iosCatalog.split('let zweizweiCanonicalArtists = [')[1]?.split(']')[0];
const androidRoster = androidCatalog.split('val defaultZweizweiMusicArtists = listOf(')[1]?.split(')')[0];
if ((iosRoster?.match(/"NICMA MUSIC"/g) ?? []).length !== 1 ||
    (androidRoster?.match(/"NICMA MUSIC"/g) ?? []).length !== 1 ||
    !iosCatalog.includes('case "nicma", "nicmamusic":') ||
    !androidCatalog.includes('"nicma", "nicmamusic" -> "NICMA MUSIC"') ||
    !androidCatalog.includes('"0OoRIo7pJjtLgg3qyf1oDS"')) {
  throw new Error('Keep one canonical NICMA MUSIC entry, aliases and existing Spotify identity.');
}
if (!iosMusic.includes('brand: musicCatalogArtistPageBrand(selectedArtist, fallback: brand.artistPageBrand)') ||
    !read('androidApp/src/main/java/com/nash/skyos/ui/SkydownApp.kt')
      .includes('brand = com.nash.skyos.ui.model.musicCatalogArtistPageBrand(selectedArtistPage ?: "Artist")')) {
  throw new Error('NICMA catalog profile must route to its existing Nicma page.');
}
for (const file of ['screen/MusicScreen.kt', 'component/MusicArtistRail.kt', 'component/MusicListeningStage.kt']) {
  if (!read('androidApp/src/main/java/com/nash/skyos/ui/' + file).includes('it.brand == musicCatalogArtistPageBrand(artist)'))
    throw new Error(`Artist artwork must use the same brand as the destination: ${file}`);
}
console.log('Artist/Studio placement, NICMA roster/route/artwork, Home destination and history deletion source checks passed; live behavior not verified.');
