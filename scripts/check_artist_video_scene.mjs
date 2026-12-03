// Source and state ownership contracts, not native navigation/provider/accessibility acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const ui = 'androidApp/src/main/java/com/nash/skyos/ui/';
for (const p of [ios + 'Models/Music/ArtistVideoSelection.swift', ui + 'model/ArtistVideoSelection.kt']) {
  const s = read(p);
  assert(s.includes('matches(') && s.includes('reconcile(') && s.includes('settled'));
  assert(!/import (SwiftUI|UIKit|AVFoundation|android\.|androidx\.)|Firebase|Firestore|URLSession|httpsCallable/.test(s));
}
const swiftArtist = read(ios + 'Views/Music/ArtistPageView.swift');
const swiftContent = read(ios + 'Views/Music/ArtistVideoCatalogContent.swift');
const kotlinCatalog = read(ui + 'component/ArtistMusicVideoCatalog.kt');
assert(swiftArtist.includes('@State private var videoPresentation = ArtistVideoCatalogPresentation()') &&
  swiftArtist.includes('videoPresentation: $videoPresentation') &&
  swiftArtist.includes('.onChange(of: artistCatalogContextID) { _, _ in videoPresentation = .init() }'),
  'Artist/session owns video focus above both panes and clears it on context change');
assert(swiftContent.includes('selection: presentation.selection') &&
  swiftContent.includes('presentation.selection.select(id: current.id, url: current.urlString)') &&
  swiftContent.includes('videos.compactMap(\\.youTubeItem)') && !swiftContent.includes('sources: results'),
  'A settled full source, never a filtered subset, reconciles exact focus');
assert(kotlinCatalog.includes('rememberSaveable(catalogContextID, stateSaver = selectionSaver)') &&
  kotlinCatalog.includes('videoSelection.reconcile(credited.map') && kotlinCatalog.includes('selection = videoSelection'),
  'Android retains the matching focus above the pane and reconciles full source snapshots');
for (const [p, marker] of [[ios + 'Views/Music/MusicVideoClipRow.swift', '.isSelected'],
  [ui + 'component/MusicVideoClipRow.kt', 'selected = isSelected']]) {
  const s = read(p); assert(s.includes(marker) && s.includes('isSelected'));
}
for (const p of [ios + 'Views/Music/MusicRelatedVideoPicker.swift', ui + 'component/MusicRelatedVideoPicker.kt'])
  assert(read(p).includes('hasSelection'), 'A selected alternate remains indicated when its disclosure is collapsed');
const swiftPlayer = read(ios + 'Views/Music/SubView/YouTubeEmbedPlayerView.swift');
const kotlinPlayer = read(ui + 'component/YouTubePlayerDialog.kt');
assert(swiftContent.includes('originArtist: artistName') && swiftArtist.includes('originArtist: displayPage.artistName') &&
  kotlinCatalog.includes('originArtist = if (artistContext) artist else ""'), 'Artist origin is supplied by the real presentation route');
for (const s of [swiftPlayer, kotlinPlayer]) {
  assert(s.includes('originArtist') && s.includes('video.player.close') && s.includes('VideoSceneHeading('));
  assert(!s.includes('skydownCinematicArrival()'), 'Do not zoom or fade the interactive provider viewport');
}
assert(swiftPlayer.indexOf('YouTubeResumeSurface(') < swiftPlayer.indexOf('VideoSceneHeading(') &&
  kotlinPlayer.indexOf('YouTubeWebPlayer(') < kotlinPlayer.indexOf('VideoSceneHeading('), 'Actual film first, identity below');
assert(swiftPlayer.includes('captureThen { dismiss() }') && (kotlinPlayer.includes('afterCapture(onDismiss)') ||
  // Hero-Phase 1: capture first, then the hero stage docks and calls onDismiss exactly once.
  (kotlinPlayer.includes('afterCapture(heroStage::close)') && kotlinPlayer.includes('onClosed = onDismiss'))),
  'The named return uses the bounded existing capture path, not fresh navigation or playback');
for (const p of [ios + 'Views/Music/SubView/VideoSceneHeading.swift', ui + 'component/VideoSceneHeading.kt']) {
  const s = read(p);
  assert(s.includes('SkydownCinemaHorizon(') && s.includes('video.player.work_identity'));
  assert(!/Timer|repeatForever|infiniteRepeatable|URLSession|Firestore|httpsCallable|\.overlay/.test(s));
}
console.log('Artist → Video → return: scoped retained focus, named bounded return and film-first native chrome. Source evidence only.');
