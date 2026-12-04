// Static source/resource contracts. No playback, account, native rendering or functional execution.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/';
const ui = android + 'java/com/nash/skyos/ui/';
const appleMusic = read(ios + 'Views/Music/MusicListeningStage.swift');
const googleMusic = read(ui + 'component/MusicListeningStage.kt');
assert(appleMusic.includes('music.scene.selected_artist') && appleMusic.includes('Text(artist).font(AppTypography.listTitle)') &&
  googleMusic.includes('music_scene_selected_artist') && /if \(listening\?\.track != null\) \{\s*Crossfade\(targetState = artist,/.test(googleMusic),
  'A focused song must not erase the selected artist identity');
for (const [path, marker] of [[ios + 'Views/Music/MusicView.swift', 'music.scene.choose_artist.detail'],
  [ui + 'screen/MusicScreen.kt', 'music_scene_choose_artist_detail']]) assert(read(path).includes(marker));
const appleFocus = read(ios + 'Views/Music/MusicFocusWork.swift');
const googleFocus = read(ui + 'component/MusicFocusWork.kt');
assert(appleFocus.includes('MusicPreviewActivityIndicator(activity: activity, colorScheme: colorScheme)') &&
  googleFocus.includes('if (hasPreview) MusicPreviewActivityIndicator(activity)'),
  'Real media activity uses one shared fixed presentation slot, not an obscured transport control');
assert(appleFocus.includes('onActivate?()') && appleFocus.includes('onOpenOriginal?()') &&
  googleFocus.includes('if (hasPreview) onActivate?.invoke() else onOpenOriginal?.invoke()'),
  'Explicit preview versus provider actions remain separate');
const appleCategory = read(ios + 'Views/Music/VideoCategoryChoice.swift');
const googleCategory = read(ui + 'component/VideoCategoryChoice.kt');
for (const token of ['columnMinimum', 'spacing', 'minimumHeight', 'radius', 'horizontalInset', 'verticalInset', 'symbolSlot']) {
  const apple = Number(appleCategory.match(new RegExp(`let ${token}: CGFloat = ([\\d.]+)`))?.[1]);
  const google = Number(googleCategory.match(new RegExp(`val ${token} = ([\\d.]+)f`))?.[1]);
  assert(Number.isFinite(apple) && apple === google, `Category geometry: ${token}`);
}
for (const source of [appleCategory, googleCategory]) {
  assert(!/lineLimit|maxLines|minimumScaleFactor|TextOverflow/.test(source), 'Category names reflow');
  assert(!/Firebase|Firestore|URLSession|Timer|Task\.sleep|delay\(|repeatForever|infiniteRepeatable/.test(source),
    'Category leaves cannot own IO or persistent motion');
}
assert(appleCategory.includes('SkydownAtmosphereWorld.video') && googleCategory.includes('SkydownAtmosphereWorld.Video'),
  'Category controls belong to the actual video room');
assert(appleCategory.includes('.accessibilityAddTraits(isSelected ? .isSelected') &&
  googleCategory.includes('selected = isSelected') && appleCategory.includes('video.catalog.category_count') &&
  googleCategory.includes('video_catalog_category_count'), 'Selection and loaded count remain explicit and accessible');
const appleRail = read(ios + 'Views/Music/VideoCategoryRail.swift');
const googleRail = read(ui + 'component/VideoCategoryRail.kt');
assert(appleRail.includes('available.append((selection, selection, 0))') && googleRail.includes('listOf(selection)'),
  'A retained category is not silently shown as All');
assert(googleRail.includes('constraints.hasBoundedWidth') && googleRail.includes('coerceIn(1, categories.size)'),
  'Unbounded preview/layout constraints cannot allocate unbounded filler columns');
const appleControls = read(ios + 'Views/Music/VideoCatalogControls.swift');
const googleBrowser = read(ui + 'component/VideoCatalogBrowser.kt');
assert(appleRail.includes('selection = id; onSelect?()') && appleControls.includes('onSelect: onBrowseRequested') &&
  read(ios + 'Views/Music/VideoHubView.swift').includes('onBrowseRequested: { showsClipSelection = true }') &&
  googleBrowser.includes('if (category != it) page = 0') && googleBrowser.includes('showsClips = true'),
  'Re-selecting the current category reveals its results again without resetting the page or starting playback');
assert(googleBrowser.includes('SkydownResetOnRealChange(') && !/LaunchedEffect\(query, format/.test(googleBrowser),
  'Android keeps the result page when the catalogue item re-enters composition; only real filter changes reset it');
assert(appleControls.includes('if !songs.isEmpty || !query.songID.isEmpty') &&
  googleBrowser.includes('if (songs.isNotEmpty() || song.isNotEmpty())'),
  'An active song filter remains inspectable when its entire option list disappears');
assert(appleControls.includes('video.catalog.filter_unavailable') && appleControls.includes('.tag(selection.wrappedValue)') &&
  googleBrowser.includes('video_catalog_filter_unavailable') && googleBrowser.includes('options.none { it.first == value }'),
  'Unavailable saved values stay truthful instead of being labeled All');
assert(googleBrowser.includes('query = it; showResults()') && googleBrowser.includes('category = it') &&
  googleBrowser.includes('playerContent()') && googleBrowser.includes('if (videos.isNotEmpty())'),
  'Actual search/filter actions reveal results; loading/empty player feedback remains independent');
for (const source of [read(ios + 'Views/Music/VideoCatalogSummary.swift'), read(ui + 'component/VideoCatalogSummary.kt')]) {
  assert(source.includes('resultCount') && source.includes('loadedCount') && source.includes('onReset'));
  assert(!/Firebase|Firestore|URLSession|Timer|Task\.sleep|delay\(|\.confirmation|Cue.Confirmation/.test(source));
}
for (const [path, selected, horizon] of [
  [ios + 'Views/Music/ArtistPageWorldHero.swift', 'typeSize >= .xxLarge || availableWidth < 360', 'SkydownCinemaHorizon('],
  [ui + 'screen/ArtistPageWorldHero.kt', 'maxWidth < 360.dp || LocalDensity.current.fontScale >= 1.3f', 'SkydownCinemaHorizon('],
]) {
  const source = read(path);
  assert(source.includes(selected) && source.includes(horizon), 'Artist identity adapts before names are squeezed');
  assert(!source.includes('SkydownLottieAccent('), 'One scene seam, not a second decorative horizon above the identity');
}
assert(read(ios + 'Views/Music/StudioServiceMenu.swift').includes('studio.services.instructions') &&
  read(ui + 'screen/NicmaHubUi.kt').includes('studio_services_instructions') &&
  read(ui + 'screen/StudioServiceRow.kt').includes('Text(packageItem.price'), 'Services explain expansion and retain visible supplied prices');
const appleArtist = read(ios + 'Views/Music/ArtistPageView.swift');
const googleArtistHero = read(ui + 'screen/ArtistPageWorldHero.kt');
assert(appleArtist.includes('proxy.scrollTo("artist.works", anchor: .top)') && appleArtist.includes('.id("artist.works")') &&
  read(ios + 'Views/Music/ArtistPageWorldHero.swift').includes('action: onOpenWorks') &&
  googleArtistHero.includes('BrandActionButton(stringResource(R.string.artist_works_explore), onSurfaceClick,'),
  'Artist works are an explicit native action with an actual destination, not a hidden photo tap');
assert(!googleArtistHero.includes('.clickable('), 'Do not restore the unlabelled enclosing identity click target');
for (const [path, marker] of [[ios + 'Views/Music/VideoClipSelectionRow.swift', 'video.selection.selected'],
  [ui + 'component/VideoClipSelectionRow.kt', 'video_selection_selected']]) {
  const source = read(path); assert(source.includes(marker) && !/\.play\(|playWhenReady\s*=|createSkydownMediaPlayer/.test(source),
    'Selection labels are not evidence of playing');
}
const keys = ['music.scene.selected_artist', 'music.scene.choose_artist', 'music.scene.choose_artist.detail',
  'studio.services.instructions', 'video.catalog.result_summary', 'video.catalog.filtered_hint',
  'video.selection.selected', 'video.catalog.browse_hint', 'video.catalog.category_count',
  'video.catalog.filter_unavailable', 'artist.works.explore'];
for (const lang of ['de', 'en']) {
  const apple = read(ios + `${lang}.lproj/Localizable.strings`);
  const google = read(android + `res/${lang === 'de' ? 'values-de' : 'values'}/strings.xml`);
  for (const key of keys) {
    const a = [...apple.matchAll(new RegExp(`^"${key.replaceAll('.', '\\.')}" = "([^"\\n]*)";`, 'gm'))];
    const b = [...google.matchAll(new RegExp(`<string name="${key.replaceAll('.', '_')}">([^<]*)</string>`, 'g'))];
    assert.equal(a.length, 1, `One iOS ${lang} key: ${key}`);
    assert.equal(b.length, 1, `One Android ${lang} key: ${key}`);
    assert.equal(a[0][1], b[0][1].replaceAll('&amp;', '&'), `Paired ${lang} guidance: ${key}`);
  }
}
console.log('Media discovery source contracts: selected artist/work, real activity, adaptive categories, loaded counts, recoverable stale filters, Studio detail semantics and paired copy. Not native/device/playback acceptance.');
