// Source/fixture contracts only. Not native layout, gestures, restoration or playback acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = p => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const ui = 'androidApp/src/main/java/com/nash/skyos/ui/';
const swift = read(ios + 'Models/Music/MusicRelatedVideoWindow.swift');
const kotlin = read(ui + 'model/MusicRelatedVideoWindow.kt');
for (const s of [swift, kotlin]) {
  assert(s.includes('pageSize = 3') && s.includes('selectedIndex') && s.includes('visibleRange(') && s.includes('reconcile('));
  assert(!/import (SwiftUI|UIKit|AVFoundation|android\.|androidx\.)|Firebase|Firestore|URLSession|httpsCallable/.test(s));
  assert(s.includes('total - 1') && !s.includes('total + 2'), 'Page arithmetic must not overflow before dividing');
}
const swiftPicker = read(ios + 'Views/Music/MusicRelatedVideoPicker.swift');
const kotlinPicker = read(ui + 'component/MusicRelatedVideoPicker.kt');
for (const s of [swiftPicker, kotlinPicker]) {
  assert(s.includes('visibleRange(') && s.includes('MusicRelatedVideoNavigation('));
  assert(!s.includes('prefix(limit)') && !s.includes('take(limit)') && !s.includes('limit + 3'), 'No accumulating clip append');
  assert(!/Crossfade\(|AnimatedContent\(|Firestore|httpsCallable|createSkydownMediaPlayer|playPreview\(|Task\.sleep|delay\(/.test(s));
}
const presentation = read(ios + 'Models/Music/ArtistVideoCatalogPresentation.swift');
assert(presentation.includes('relatedWindows: [String: MusicRelatedVideoWindow]'));
assert(read(ios + 'Views/Music/ArtistVideoCatalogContent.swift').includes('$presentation.relatedWindow(for: "song:" + song.id)') &&
  read(ios + 'Views/Music/ArtistPageView.swift').includes('$videoPresentation.relatedWindow(for: "track:\\(track.trackId)")'),
  'Both native Artist entry paths borrow their session-owned windows');
const saver = read(ui + 'component/MusicRelatedVideoWindowState.kt');
assert(saver.includes('listOf(it.expanded, it.page)') && saver.includes('rememberSaveable(stateSaver = saver)'));
assert(kotlinPicker.includes('key(video.id)') && swiftPicker.includes('retainedWindow ?? $localWindow'));
for (const p of [ios + 'Views/Music/MusicRelatedVideoNavigation.swift', ui + 'component/MusicRelatedVideoNavigation.kt']) {
  const s = read(p);
  assert(s.includes('SkydownPageControls(') && s.includes('music.related.pages') && s.includes('music.related.show_selected'));
  assert(s.includes('visibleRange(') && s.includes('.enter('));
  assert(!/onSelect|onOpen|URLSession|Firestore|httpsCallable|playPreview|Timer|delay\(/.test(s), 'Return-to-selection only changes the local window');
}
assert(read(ios + 'Utilities/Design/SkydownPageControls.swift').includes('SkydownActionTokens.minimumTarget') &&
  read(ui + 'component/SkydownPageControls.kt').includes('SkydownActionTokens.minimumTarget'), 'Shared 48-point/dp pager targets');
const fixture = JSON.parse(read('scripts/tests/fixtures/music-related-window.json'));
assert.equal(fixture.schemaVersion, 1);
assert.equal(fixture.scenarios.length, 9);
assert.equal(fixture.scenarios.reduce((n, s) => n + s.actions.length, 0), 34);
assert(read('androidApp/build.gradle.kts').includes('fixtures/music-related-window.json'));
console.log('Related videos: bounded three-clip pages, retained Artist windows, selected-page reveal and shared vectors. Source evidence only.');
