// Source/schema contracts only; not rendering, native lifecycle or provider acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const swift = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
for (const [path, budget] of [
  [swift + 'Models/Music/VideoCatalogArtistIndex.swift', 120],
  [swift + 'Models/Music/VideoCatalogSearchText.swift', 40],
  [swift + 'Models/Music/VideoCatalogSearchSnapshot.swift', 45],
  [android + 'ui/model/VideoCatalogArtistIndex.kt', 120],
  [android + 'ui/model/VideoCatalogSearchText.kt', 45],
  [android + 'ui/model/VideoCatalogQuery.kt', 80],
]) {
  const source = read(path);
  assert(source.split('\n').length <= budget, `Keep video-search policies bounded: ${path}`);
  assert(!/import (?:Firebase|SwiftUI|UIKit|androidx\.|com\.google\.firebase)|URLSession|httpsCallable/.test(source),
    `Search policy must not initialize SDKs or own IO: ${path}`);
}
for (const path of [swift + 'Models/Music/VideoCatalogArtistIndex.swift', android + 'ui/model/VideoCatalogArtistIndex.kt']) {
  const source = read(path);
  assert(source.includes('searchNames') && source.includes('selectionID') && source.includes('pageID'),
    `Keep factual credits, alias expansion and stable selection distinct: ${path}`);
  assert(!/startsWith\("(?:page|credit):|hasPrefix\("(?:page|credit):/.test(source),
    'Presentation option IDs must not be decoded from old raw credit selections');
}
const hub = read(swift + 'Views/Music/VideoHubView.swift');
const controls = read(swift + 'Views/Music/VideoCatalogControls.swift');
const browser = read(android + 'ui/component/VideoCatalogBrowser.kt');
assert(controls.split('\n').length <= 120 && browser.split('\n').length <= 180,
  'Keep native search controls as bounded presentation leaves');
assert(hub.includes('artistIndex: catalogArtistIndex') && hub.includes('catalogSearchSnapshot.receive(') &&
  hub.includes('isEditing: editingVideoID != nil') && hub.includes('catalogSearchSnapshot.editingEnded()'),
  'Both iOS global surfaces need the same snapshot, deferred while an inline draft is edited');
assert(controls.includes('updated.artist = option.artist; updated.artistPageID = option.pageID') &&
  controls.includes('artistIndex.selectionID('), 'iOS must set both artist fields from an actual choice');
assert(browser.includes('remember(artistPages) { VideoCatalogArtistIndex(artistPages) }') &&
  browser.includes('VideoCatalogQuery(query, channel, format, category, artist, song, artistPageID).results(') &&
  browser.includes('rememberSaveable { mutableStateOf("") }') &&
  // Current form clamps only once videos are loaded, so a restored page survives the initial empty snapshot.
  (browser.includes('LaunchedEffect(lastPage) { page = page.coerceIn(0, lastPage) }') ||
    browser.includes('LaunchedEffect(lastPage, videos.isNotEmpty()) { if (videos.isNotEmpty()) page = page.coerceIn(0, lastPage) }')) &&
  browser.includes('val current = page.coerceIn(0, lastPage)'),
  'Android global search must reuse loaded snapshots and the paired query policy');
assert(!/observePages|observeVideos|FirebaseFirestore|httpsCallable/.test(controls + browser),
  'Presentation search must not create another backend subscription or request');
const fixture = JSON.parse(read('scripts/tests/fixtures/video-catalog-alias-search.json'));
assert.equal(fixture.schemaVersion, 1);
assert.equal(fixture.scenarios.length, 9);
assert.equal(fixture.scenarios.flatMap(s => s.cases).length, 45);
assert.equal(fixture.scenarios.flatMap(s => s.selections ?? []).length, 12);
assert(fixture.scenarios.flatMap(s => s.cases).some(c => c.query.text?.includes('\u00a0') && c.query.text.includes('\t')),
  'Shared Unicode fixtures must contain actual decoded NBSP/tab characters');
console.log('Global video alias source contracts: bounded SDK-free index/query, stable selections, snapshot reuse and paired fixture. Not native/runtime acceptance.');
