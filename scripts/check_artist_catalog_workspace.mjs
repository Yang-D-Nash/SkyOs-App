// Static source contracts only. No SDK/player initialization, behavioral tests or visual-parity claim.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
const precedes = (source, first, second) => source.indexOf(first) >= 0 &&
  source.indexOf(second) >= 0 && source.indexOf(first) < source.indexOf(second);
const swiftState = read(ios + 'Models/Music/ArtistCatalogWorkspaceState.swift');
const androidState = read(android + 'ui/model/ArtistCatalogWorkspaceState.kt');
for (const source of [swiftState, androidState]) {
  assert(source.includes('contextID') && source.includes('trackLimit') && source.includes('showMore') &&
    source.includes('showFewer') && source.includes('visibleTrackCount') && source.includes('restore'),
    'Retained pane and bounded track window live in a focused presentation policy');
  assert(!/import (SwiftUI|UIKit|AVFoundation|android\.|androidx\.)|Firebase|Firestore|URLSession|httpsCallable/.test(source),
    'Pane/window state cannot own platform UI, infrastructure or playback');
}
assert(swiftState.includes('if contextID != self.contextID') && androidState.includes('if (this.contextID == contextID)'),
  'Only another stable context resets the workspace');
assert(swiftState.includes('addingReportingOverflow(6)') && androidState.includes('Int.MAX_VALUE - 6') &&
  swiftState.includes('$0 >= 4') && androidState.includes('it >= 4'),
  'Window expansion and restored values remain defensively bounded');
const swiftWorkspace = read(ios + 'Views/Music/ArtistCatalogWorkspace.swift');
const androidWorkspace = read(android + 'ui/component/ArtistCatalogWorkspace.kt');
assert(swiftWorkspace.includes('@State private var workspace: ArtistCatalogWorkspaceState') &&
    swiftWorkspace.includes('@Binding var videoPresentation: ArtistVideoCatalogPresentation') &&
  swiftWorkspace.includes('if workspace.pane == .songs { songs($workspace) }') &&
  swiftWorkspace.includes('else { videos($videoPresentation) }'),
  'The Swift workspace borrows retained video state while mounting only the selected feature');
assert(androidWorkspace.includes('key(state.contextID)') && androidWorkspace.includes('rememberSaveableStateHolder()') &&
  androidWorkspace.includes('retained.SaveableStateProvider(state.pane.rawValue)') &&
  androidWorkspace.includes('ArtistCatalogPane.Songs -> songs()') && androidWorkspace.includes('ArtistCatalogPane.Videos -> videos()'),
  'Android retains saveable presentation per pane, not a second hidden feature tree');
assert(swiftWorkspace.includes('typeSize >= .xxLarge || availableWidth < 320') &&
  swiftWorkspace.includes('panePicker.pickerStyle(.segmented)') &&
  swiftWorkspace.includes('minHeight: 48') && swiftWorkspace.includes('.isSelected'),
  'Swift exposes full-width 48-point choices at large type/narrow width instead of shrinking segmented labels');
assert(androidWorkspace.includes('maxWidth < 320.dp || LocalDensity.current.fontScale >= 1.3f') &&
  androidWorkspace.includes('FilterChip(selected = state.pane == pane') &&
  androidWorkspace.includes('SingleChoiceSegmentedButtonRow(Modifier.fillMaxWidth())') &&
  androidWorkspace.includes('heightIn(min = 48.dp)'),
  'Android exposes the corresponding narrow/large-text branch with accessible selected 48-dp choices');
for (const source of [swiftWorkspace, androidWorkspace]) {
  assert(!/Firebase|Firestore|URLSession|httpsCallable|createSkydownMediaPlayer\(|ArtistVideoCatalogViewModel\(|Crossfade\(|\.sheet\(/.test(source),
    'Workspace composition must not construct a data/player owner, modal or duplicate crossfade tree');
}
const presentation = read(ios + 'Models/Music/ArtistVideoCatalogPresentation.swift');
for (const field of ['search', 'formatRawValue', 'category', 'visibleCount', 'unavailableVideoTitle']) {
  assert(presentation.includes(`var ${field}`), `Retain video field ${field} above conditional content`);
}
assert(presentation.includes('guard self.artistPageID != artistPageID else { return }'),
  'Re-entering the same video pane must not reset the retained filters/window');
const wrapper = read(ios + 'Views/Music/ArtistVideoCatalogSection.swift');
const content = read(ios + 'Views/Music/ArtistVideoCatalogContent.swift');
assert(wrapper.includes('presentation: Binding<ArtistVideoCatalogPresentation>? = nil') &&
  wrapper.includes('presentation: presentation ?? $localPresentation') &&
  wrapper.includes('isContextCurrent: isContextCurrent') && content.includes('@Binding var presentation:'),
  'Existing callers retain local defaults; Artist callers pass retained state and the current-context predicate');
assert(!/ArtistVideoCatalogViewModel\(\)|model\.cancel\(\)/.test(wrapper + content),
  'Switching panes borrows the existing model instead of creating or cancelling an observer');
const videoTap = content.split('relatedWindow: $presentation.relatedWindow(for: "song:" + song.id)) { item in')[1]?.split('if results.count > visibleCount')[0] ?? '';
assert(videoTap.includes('guard isContextCurrent(), presentation.artistPageID == artistPageID') &&
  videoTap.indexOf('guard isContextCurrent()') < videoTap.indexOf('onOpenVideo?()') &&
  videoTap.indexOf('SongVideoHandoff.currentVideo') < videoTap.indexOf('onOpenVideo?()') &&
  videoTap.indexOf('onOpenVideo?()') < videoTap.indexOf('selectedVideo = current'),
  'A current session/page and exact loaded video must be confirmed before media handoff or modal publication');
assert(content.includes('action: { guard isContextCurrent() else { return }; (onRetry ??') &&
  content.includes('.sheet(item: $selectedVideo)') && content.includes('.onChange(of: model.contentRevision)') &&
  content.includes('SongVideoHandoff.currentVideo(selectedVideo, songs: model.songs) == nil'),
  'Retry is current-context guarded and active modal source disappearance remains revalidated');
const swiftArtist = read(ios + 'Views/Music/ArtistPageView.swift');
assert(swiftArtist.includes('authManager.currentSessionIdentity.uuidString + "|" + page.id') &&
  swiftArtist.includes('isContextCurrent: { artistCatalogContextID == context }') &&
  swiftArtist.includes('.id(context)') && swiftArtist.includes('videoPresentation: $videoPresentation') &&
  swiftArtist.includes('.onChange(of: artistCatalogContextID)'), 'Retained Artist presentation and callbacks are session/page scoped');
assert(swiftArtist.includes('tracksViewModel.isLoading || !tracksViewModel.hasSettled(for: catalogLookupName)') &&
  swiftArtist.includes('guard !catalogSongsLoading, tracksViewModel.errorMessage == nil else { return nil }') &&
  swiftArtist.includes('tracksViewModel.tracks.first { audioManager.isSelected'),
  'Initial/unsettled/error data cannot fabricate an empty result or reuse an unloaded selected song');
const tracksModel = read(ios + 'ViewModels/Music/ArtistPageTracksViewModel.swift');
assert(tracksModel.includes('settledArtist = nil') && tracksModel.includes('if !Task.isCancelled { settledArtist = name }') &&
  tracksModel.includes('guard requestID == identity, !Task.isCancelled else { return }'),
  'Only the current noncancelled request can settle an Artist source');
const swiftActivate = swiftArtist.split('private func activateCatalogTrack(')[1]?.split('private func openCatalogOriginal(')[0] ?? '';
const swiftOriginal = swiftArtist.split('private func openCatalogOriginal(')[1]?.split('private func showCatalogSourceChanged(')[0] ?? '';
const swiftCurrent = swiftArtist.split('private func currentCatalogTrack(')[1]?.split('private func activateCatalogTrack(')[0] ?? '';
assert(swiftCurrent.includes('guard artistCatalogContextID == context else { return nil }') &&
  swiftCurrent.includes('guard !catalogSongsLoading, tracksViewModel.errorMessage == nil') &&
  swiftCurrent.includes('SongVideoHandoff.currentTrack(proposed, in: tracksViewModel.tracks)'),
  'The shared current-track gate checks session/page, readiness and exact loaded identity');
assert(swiftActivate.includes('currentCatalogTrack(proposed, context: context)') &&
  precedes(swiftActivate, 'currentCatalogTrack(', 'pauseHeroMedia()') &&
  precedes(swiftOriginal, 'currentCatalogTrack(', 'audioManager.pause()') &&
  swiftOriginal.includes('guard destination(current) == url else') && precedes(swiftOriginal, 'guard destination(current)', 'openURL(url)'),
  'Preview/original taps must validate the current exact source before pause/provider handoff');
const androidCatalog = read(android + 'ui/component/ArtistMusicVideoCatalog.kt');
const androidArtist = read(android + 'ui/screen/ArtistPageScreen.kt');
assert(androidArtist.includes('catalogContextID = "$playbackGeneration|${page.slug}"') &&
  androidArtist.includes('currentPageSlug == page.slug && playbackGeneration == com.nash.skyos.data.AppSessionStore.sessionGeneration.value'),
  'Android callbacks and retained workspace distinguish a new account generation on the same page');
assert(androidArtist.includes('isLoadingTracks by remember(page.slug) { mutableStateOf(true) }') &&
  androidArtist.includes('kotlinx.coroutines.currentCoroutineContext().ensureActive()'),
  'Initial Android Artist load is not an empty result; cancelled transport responses cannot publish');
assert(androidCatalog.includes('ArtistCatalogTrackSource.focused(tracks, currentTracksReady.value, playback)') &&
  androidCatalog.includes('ArtistCatalogTrackSource.current(track, currentTracks.value, currentTracksReady.value)') &&
  androidCatalog.includes('val allowsArtistAction = { currentContext.value == catalogContextID && isArtistContextCurrent() }'),
  'Focused and actionable Android songs must come from the current ready source');
const androidActivate = androidCatalog.split('val activateTrack: (Track) -> Unit =')[1]?.split('val openOriginalTrack:')[0] ?? '';
const androidOriginal = androidCatalog.split('val openOriginalTrack: (Track) -> Unit =')[1]?.split('val focusedTrack')[0] ?? '';
assert(precedes(androidActivate, 'ArtistCatalogTrackSource.current(', 'onBeforeVideo()') &&
  precedes(androidOriginal, 'ArtistCatalogTrackSource.current(', 'current?.let') &&
  precedes(androidOriginal, 'current?.let', 'preview.pause()'),
  'Android source revalidation precedes media pause and external handoff');
assert(androidCatalog.includes('ArtistCatalogWorkspace(state = workspace') &&
  androidCatalog.indexOf('selected?.let { video ->') > androidCatalog.indexOf('ArtistCatalogWorkspace(state = workspace') &&
    androidCatalog.includes('SongVideoHandoff.currentVideo(opened, credited) == null'),
  'Android modal and source revalidation remain above/outside the conditional pane');
for (const [path, expected] of [
  [ios + 'Models/Music/ArtistCatalogFocusSource.swift', 'originalURL(track)?.absoluteString'],
  [android + 'ui/model/ArtistCatalogTrackSource.kt', 'originalURL(track)'],
]) {
  const source = read(path);
  assert(source.includes(expected) && source.includes('https') && source.includes('22') &&
    !/Firebase|Firestore|URLSession|httpsCallable|AVPlayer|createSkydownMediaPlayer/.test(source),
    'Focus presentation resolves exact existing original destinations without adding IO or a search substitute');
}
const androidSource = read(android + 'ui/model/ArtistCatalogTrackSource.kt');
assert(androidSource.includes('if (!ready) null else tracks.firstOrNull(playback::isTrack)') &&
  androidSource.includes('SongVideoHandoff.currentTrack(proposed, tracks)?.takeIf { originalURL(it) == originalURL(proposed) }'),
  'Android focus is loaded/ready and original taps cannot use a changed provider URL on the same preview');
const fixturePath = 'scripts/tests/fixtures/artist-catalog-workspace.json';
const fixture = JSON.parse(read(fixturePath));
assert.equal(fixture.schemaVersion, 1, 'The shared fixture retains its explicit schema');
assert(Array.isArray(fixture.scenarios));
assert.equal(fixture.scenarios.length, 7, 'Keep all seven shared presentation scenarios');
assert.equal(new Set(fixture.scenarios.map(scenario => scenario.id)).size, 7, 'Scenario identities remain unique');
assert.equal(fixture.scenarios.reduce((total, scenario) => total + scenario.actions.length, 0), 41,
  'Keep all shared action vectors rather than an unparsed fixture marker');
for (const scenario of fixture.scenarios) {
  assert(typeof scenario.id === 'string' && scenario.id.length > 0 && typeof scenario.contextID === 'string');
  assert(Array.isArray(scenario.actions) && scenario.actions.length > 0);
  for (const action of scenario.actions) {
    assert(['observe', 'more', 'fewer', 'select', 'enter', 'restore'].includes(action.kind));
    assert(action.expected && typeof action.expected.contextID === 'string' &&
      ['songs', 'videos'].includes(action.expected.pane) && Number.isSafeInteger(action.expected.trackLimit) &&
      Number.isSafeInteger(action.expected.visibleCount), 'Each vector has an explicit typed presentation expectation');
  }
}
const gradleTestInputs = read('androidApp/build.gradle.kts')
  .split('tasks.withType<org.gradle.api.tasks.testing.Test>().configureEach {')[1] ?? '';
assert(gradleTestInputs.includes(`rootProject.file("${fixturePath}")`) && gradleTestInputs.includes('inputs.files(') &&
  gradleTestInputs.includes('.withPathSensitivity(org.gradle.api.tasks.PathSensitivity.RELATIVE)'),
  'The shared fixture is an actual declared Android test input, not a runtime resource');
const workspaceKeys = ['title', 'songs', 'videos', 'songs_hint', 'videos_hint', 'loading.title', 'loading.body',
  'error.title', 'error.body', 'empty.title', 'empty.body', 'more', 'fewer', 'source_changed'];
const decodeXML = value => value.replaceAll('&amp;', '&').replaceAll('&lt;', '<').replaceAll('&gt;', '>')
  .replaceAll('&quot;', '"').replaceAll('&apos;', "'");
for (const language of ['de', 'en']) {
  const swiftCopy = read(ios + `${language}.lproj/Localizable.strings`);
  const androidCopy = read(`androidApp/src/main/res/${language === 'de' ? 'values-de' : 'values'}/strings.xml`);
  for (const suffix of workspaceKeys) {
    const key = `artist.workspace.${suffix}`;
    const escaped = key.replaceAll('.', '\\.');
    const swiftMatches = [...swiftCopy.matchAll(new RegExp(`^"${escaped}" = "([^"\\n]*)";`, 'gm'))];
    const androidMatches = [...androidCopy.matchAll(new RegExp(`<string name="${key.replaceAll('.', '_')}">([^<]*)</string>`, 'g'))];
    assert.equal(swiftMatches.length, 1, `Exactly one iOS ${language} workspace key: ${key}`);
    assert.equal(androidMatches.length, 1, `Exactly one Android ${language} workspace key: ${key}`);
    assert(swiftMatches[0][1].trim().length > 0, `A required workspace label cannot be empty: ${key}`);
    assert.equal(swiftMatches[0][1], decodeXML(androidMatches[0][1]), `Paired ${language} workspace copy: ${key}`);
  }
}
console.log('Artist workspace source/resource contracts: retained responsive panes/windows, borrowed models, settled loaded focus, current-source/session guards, parsed shared fixture and scoped DE/EN copy. Not native/runtime/security or full-localization acceptance.');
