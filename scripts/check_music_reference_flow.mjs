// Source contracts only: no gestures, playback, network or visual-parity assertion.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';

const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';
const home = read(ios + 'Views/Home/HomeHero.swift');
const androidHome = read(android + 'ui/screen/HomeScreen.kt');
for (const source of [home, androidHome]) {
    assert(source.includes('home.music.open'), 'Home needs an independently addressable music action');
    assert(source.includes('onOpenMusicForArtist'), 'Home must carry canonical artist context to music');
}
assert(home.includes('ArtistPageCatalogResolver.resolve(name: credit') &&
    read(ios + 'Models/Music/ArtistPageCatalogResolver.swift').includes('guard unique.count <= 1') &&
    androidHome.includes('ArtistPageCatalog.resolve'),
    'Ambiguous credits must not guess an artist page');
assert(read(ios + 'Views/Home/HomeMediaCluster.swift').includes('HomeReleasePlaybackCompanion') &&
    androidHome.includes('HomeReleasePlaybackCompanion'), 'Current release playback must remain available below CMS hero copy');
assert(!read(ios + 'Views/Home/HomeMediaCluster.swift').includes('struct HomeLatestReleaseCard') &&
    !androidHome.includes('fun HomeLatestReleaseCard'), 'Do not stack another large album card below the featured work');

const root = read(ios + 'Views/MainTabView.swift');
const androidRoot = read(android + 'ui/SkydownApp.kt');
assert(root.includes('pendingZweizweiCatalogArtistRequest == consumed') &&
    androidRoot.includes('pendingMusicCatalogArtistRequest == consumed'),
    'Consuming an older request must not erase a newer artist request');
assert(read(ios + 'Views/Music/ZweizweiTabView.swift').includes('catalogInitialArtist = highlightedSocialArtist') &&
    androidRoot.includes('catalogInitialArtist = highlightedSocialArtist'),
    'Leaving music for Studio must retain the latest selected artist');
assert(read(ios + 'Views/Music/ZweizweiTabView.swift').includes('brand: ArtistPageCatalogResolver.brand(for: artistName'),
    'Direct Home artist routes must resolve the same brand/profile as music, including NICMA');
assert(androidRoot.includes('catalogStateHolder.SaveableStateProvider("music.catalog")'),
    'Artist/Studio return must restore Android catalog search, list position and expanded state');

const music = read(ios + 'Views/Music/MusicView.swift');
const androidMusic = read(android + 'ui/screen/MusicScreen.kt');
const androidArtistVisit = androidRoot.split('onOpenArtistPage = { artistName ->').at(-1)?.split('},')[0];
assert(music.includes('case .artistPage(let name, let brand, let pageID):') &&
    music.includes(String.raw`openArtistPage(page, source: SkydownHeroSourceID.artistPortrait("card.\(artist)"))`) &&
    androidArtistVisit?.includes('catalogInitialArtist = highlightedSocialArtist') &&
    !androidArtistVisit.includes('catalogInitialArtist = artistName'),
    'Visiting an artist must not replace the source catalog selection');
assert(music.includes('MusicEntryRequestID(artist: initialArtist, revision: entryRequestRevision)') &&
    androidMusic.includes('LaunchedEffect(initialArtist, initialArtistRequestRevision)'),
    'A reused music screen must accept a new explicit artist request');
assert(music.includes('MusicCatalogEntryDecision.resolve(') && androidMusic.includes('MusicCatalogEntryDecision.resolve(') &&
    music.includes('if decision.shouldResetContext') && androidMusic.includes('if (decision.shouldResetContext)'),
    'An explicit Home arrival must be distinguished from an ordinary artist return');
assert(/if \(decision.shouldSelectArtist\) \{[^{}]*\}\s*if \(decision.shouldResetContext\)/s.test(androidMusic),
    'Reset must be independent of selecting a different artist, including same-artist Home requests');
assert(music.includes('scrollProxy.scrollTo("music.catalog.start", anchor: .top)') &&
    androidMusic.includes('scroll.scrollTo(0)'), 'Fresh artist context must start at the listening scene');
assert(music.indexOf('listeningStage\n') < music.indexOf('discoveryShelf\n') &&
    androidCatalogHasListeningSlot(), 'Selected listening must precede choosing another artist');
assert(music.includes('trackReloadRevision') && music.includes('artist.catalog.retry') &&
    androidMusic.includes('onRetryTracks'), 'Song-load failure needs explicit recovery, not forced artist changes');
const androidCatalog = read(android + 'ui/component/ArtistMusicVideoCatalog.kt');
assert(androidCatalog.includes('onRetryTracks') &&
    androidCatalog.includes('LaunchedEffect(tracks, currentTracksReady.value, credited, loading, failed, source.snapshot.revision)') &&
    androidCatalog.includes('SongVideoHandoff.currentVideo(opened, credited) == null') &&
    androidCatalog.includes('currentTracksReady.value && SongVideoHandoff.resolve(opened, track, tracks, credited) == null'),
    'Keep recovery separate and revalidate both the loaded clip and its originating song');
assert(!androidCatalog.includes('createSkydownMediaPlayer(') &&
    androidCatalog.includes('rememberMusicPreviewSession()') &&
    read(android + 'data/music/AndroidMusicPreviewPlayer.kt').includes('createSkydownMediaPlayer('),
    'Listening stage and song rows must borrow the app feature session, not create a local preview player');
const artistVideosWrapper = read(ios + 'Views/Music/ArtistVideoCatalogSection.swift');
const artistVideos = read(ios + 'Views/Music/ArtistVideoCatalogContent.swift');
assert(artistVideosWrapper.includes('@ObservedObject var model: ArtistVideoCatalogViewModel') &&
    artistVideos.includes('@ObservedObject var model: ArtistVideoCatalogViewModel') &&
    artistVideosWrapper.includes('ArtistVideoCatalogContent(artistPageID: artistPageID, model: model') &&
    !/ArtistVideoCatalogViewModel\(\)|model\.cancel\(\)/.test(artistVideosWrapper + artistVideos) &&
    music.includes('model: videoCatalogViewModel') &&
    read(ios + 'Views/Music/ArtistPageView.swift').includes('model: videoCatalogViewModel'),
    'Visible videos and linked song videos must share the feature-owned model, not competing child listeners');
assert(artistVideos.includes('ArtistVideoCategoryPicker') && artistVideos.includes('.sheet(item: $selectedVideo)'),
    'Artist videos need categories and a player presentation separate from catalog state');
assert(artistVideos.includes('.onChange(of: model.contentRevision)') && artistVideos.includes('unavailableVideoTitle'),
    'Removed loaded catalog links must not silently substitute another video');
const androidVideoSection = read(android + 'ui/component/ArtistVideoCatalogSection.kt');
assert(androidVideoSection.includes('rememberSaveable(catalogContextID)') && androidVideoSection.includes('+ category'),
    'Artist filtering must survive a player return and retain an emptied category');
const categoryPicker = read(ios + 'Views/Music/ArtistVideoCategoryPicker.swift');
assert(categoryPicker.includes('availableCategories.count > 1 || !selection.isEmpty') &&
    categoryPicker.includes('if showsCategoryChoice'),
    'Do not show redundant Artist categories; active filters must stay recoverable');
assert(androidVideoSection.includes('availableCategories.size > 1 || category.isNotBlank()') &&
    androidVideoSection.includes('if (showsCategoryPicker)'),
    'Android must use the same useful-choice or active-filter visibility rule');
const controls = read(ios + 'Views/Music/MusicCatalogControls.swift');
assert(controls.includes('availableFormats.count > 1 || format != .all') &&
    androidVideoSection.includes('availableFormats.size > 1 || format.isNotBlank()'),
    'Format controls need real alternatives; active formats must remain clearable');
assert(!controls.includes('resultCount') && artistVideos.includes('artist.catalog.result_summary') &&
    androidVideoSection.includes('artist_catalog_result_summary'),
    'One accurate work/video summary, not duplicated generic result counters');
assert(controls.includes('onResetFilters') && artistVideos.includes('onResetFilters: resetFilters') &&
    androidVideoSection.includes('search = ""; format = ""; category = ""; limit = 6'),
    'A reset must clear the whole local filter selection');
assert(artistVideos.includes('if hasActiveFilters { catalogControls }') &&
    androidVideoSection.includes('videos.isNotEmpty() || search.isNotBlank()'),
    'Empty loaded data must not hide an active search');
const swiftRow = read(ios + 'Views/Music/MusicCatalogSongRow.swift');
const androidRow = read(android + 'ui/component/MusicCatalogSongRow.kt');
assert(swiftRow.includes('alwaysDisclose: true') && androidRow.includes('alwaysDisclose = true') &&
    swiftRow.includes('music.catalog.play.') && androidRow.includes('music.catalog.play.'),
    'Each work needs one primary playback target with initially collapsed alternate versions');
assert(read(ios + 'Views/Music/MusicRelatedVideoPicker.swift').includes('items.count == 1 && !alwaysDisclose') &&
    read(android + 'ui/component/MusicRelatedVideoPicker.kt').includes('!alwaysDisclose && videos.size == 1'),
    'A single alternate must not bypass the work disclosure');
const swiftArtist = read(ios + 'Views/Music/ArtistPageView.swift');
const swiftWorkspace = read(ios + 'Views/Music/ArtistCatalogWorkspace.swift');
const androidArtist = read(android + 'ui/screen/ArtistPageScreen.kt');
assert(swiftArtist.includes('showsArtistStory = false') && swiftArtist.includes('ArtistCatalogWorkspace(contextID: context') &&
    swiftWorkspace.includes('if workspace.pane == .songs { songs($workspace) }') &&
    swiftWorkspace.includes('else { videos($videoPresentation) }') &&
    androidArtist.includes('artistContext = true') && androidCatalog.includes('if (artistContext) {') &&
    androidCatalog.includes('ArtistCatalogWorkspace(state = workspace'),
    'Artist works use the retained two-pane workspace, not a legacy videosFirst switch');
const swiftArtistBody = swiftArtist.split('var body: some View {')[1]?.split('.interactiveDismissDisabled')[0] ?? '';
assert(swiftArtistBody.indexOf('catalogWorkspace') >= 0 &&
    swiftArtistBody.indexOf('catalogWorkspace') < swiftArtistBody.indexOf('artistDetailsCard') &&
    androidArtist.indexOf('com.nash.skyos.ui.component.ArtistMusicVideoCatalog(') >= 0 &&
    androidArtist.indexOf('com.nash.skyos.ui.component.ArtistMusicVideoCatalog(') <
        androidArtist.indexOf('ArtistPageStoryCard(page = displayPage'),
    'The actual Artist workspace must precede biography/story content on both platforms');
assert(androidArtist.includes('BackHandler(onBack = { requestLeave() })') &&
    androidArtist.includes('onClick = { requestLeave() }'),
    'Hardware and visible Artist return must share the edit-aware path');
assert(read(android + 'ui/screen/NicmaProducerScreen.kt').includes('initialProfile: String = nicmaProfileStudio'),
    'The Studio service must open the Studio offer, not silently substitute the artist profile');
const swiftPlayer = read(ios + 'Views/Music/SubView/YouTubeEmbedPlayerView.swift');
const androidPlayer = read(android + 'ui/component/YouTubePlayerDialog.kt');
assert(swiftPlayer.includes('.interactiveDismissDisabled()') &&
    swiftPlayer.includes('.accessibilityAction(.escape) { captureThen { dismiss() } }') &&
    androidPlayer.includes('onDismissRequest = closeWithHero'),
    'User close controls must confirm or time out the final position sample before teardown');
for (const source of [swiftPlayer, androidPlayer]) {
    assert(source.includes('video.player.close') && source.includes('video.player.external'),
        'Player close and external destination need independently addressable actions');
    assert(source.includes('video.player.menu.reload') && source.includes('reloadPlayer()'),
        'Manual reload must remain accessible even when an HTTP-200 page is not playable');
}
assert(swiftPlayer.includes('world: .video') && androidPlayer.includes('SkydownAtmosphereWorld.Video') &&
    androidPlayer.includes('systemBarsPadding()'), 'The viewer must continue the film world and respect native safe areas');
assert(swiftPlayer.includes('YouTubePlayerLoadStatus(') &&
    read(ios + 'Models/Music/YouTubePlayerLoadPresentation.swift').includes('self == .failed || self == .slow') &&
    androidPlayer.includes('YouTubePlayerLoadStatus(') &&
    read(android + 'ui/component/YouTubePlayerLoadStatus.kt').includes('presentation.showsRecovery'),
    'Recovery warnings must not be the default healthy playback presentation');
assert((swiftPlayer.match(/guard attempt == reloadID, account == session.accountRevision/g) ?? []).length === 3,
    'Load, error and close-action callbacks must reject old reload and account contexts');
assert(read(ios + 'Views/Home/HomeReleaseMetadata.swift').includes('skydownReleaseDateText') &&
    read(ios + 'Views/Music/ArtistPageView.swift').includes('skydownLatestReleaseDateText') &&
    read(android + 'ui/screen/ArtistPageScreen.kt').includes('skydownLatestReleaseDateText'),
    'Home and Artist must share the release date policy rather than display raw timestamps');
const swiftClip = read(ios + 'Views/Music/MusicVideoClipRow.swift');
const androidClip = read(android + 'ui/component/MusicVideoClipRow.kt');
for (const [token, expected] of Object.entries({titleSize: 17, metadataSize: 13.4, artworkWidth: 96, artworkHeight: 54, compactBreakpoint: 300, playIconSize: 24})) {
    const pattern = new RegExp(`(?:let|val) ${token}(?::[^=]+)? = ([0-9.]+)`);
    assert.equal(Number(swiftClip.match(pattern)?.[1]), expected, `Swift clip ${token}`);
    assert.equal(Number(androidClip.match(pattern)?.[1]), expected, `Android clip ${token}`);
}
assert(swiftRow.includes('MusicVideoClipRow(') && androidRow.includes('MusicVideoClipRow(') &&
    read(ios + 'Views/Music/MusicRelatedVideoPicker.swift').includes('MusicVideoClipRow(') &&
    read(android + 'ui/component/MusicRelatedVideoPicker.kt').includes('MusicVideoClipRow('),
    'Primary works and alternate clips must reuse the same playback leaf');
assert(swiftRow.includes('skydownYouTubeThumbnailURL(from: item.urlString)') && !swiftRow.includes('sourceFileID'),
    'A valid video URL must not lose its artwork merely because a redundant file ID is missing');

console.log('Home → Music → Artist → Video source contracts passed; not native visual/gesture acceptance.');

function androidCatalogHasListeningSlot() {
    const source = read(android + 'ui/component/ArtistMusicVideoCatalog.kt');
    const stage = source.indexOf('listeningStage?.invoke');
    return stage >= 0 && source.indexOf('afterListeningStage?.invoke') > stage;
}
