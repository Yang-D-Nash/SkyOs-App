package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.saveable.listSaver
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.ui.model.VideoHubItem
import com.nash.skyos.ui.model.VideoYouTubeItem
import com.nash.skyos.ui.screen.openExternalLink
import com.nash.skyos.ui.viewmodel.ArtistVideoCatalogViewModel
import com.skydown.shared.model.Track
import com.nash.skyos.ui.model.MusicPreviewIdentity
import com.nash.skyos.ui.model.MusicPreviewPhase
import com.nash.skyos.data.ArtistPagesStore
import com.nash.skyos.data.ArtistPageCatalog
import com.nash.skyos.ui.model.ArtistVideoCatalogSnapshot
import com.nash.skyos.ui.model.SongVideoHandoff
import com.nash.skyos.ui.model.ArtistCatalogTrackSource
import com.nash.skyos.ui.model.ArtistCatalogWorkspaceState
import com.nash.skyos.ui.model.ArtistVideoSelection

/** Shared music/artist catalogue. Firebase reads remain owned by the feature model. */
@Composable
fun ArtistMusicVideoCatalog(
    artist: String,
    tracks: List<Track> = emptyList(),
    tracksLoading: Boolean = false,
    tracksError: String? = null,
    onBeforeVideo: () -> Unit = {},
    model: ArtistVideoCatalogViewModel? = null,
    listeningStage: (@Composable (MusicStageListeningState) -> Unit)? = null,
    afterListeningStage: (@Composable () -> Unit)? = null,
    artistContext: Boolean = false,
    videosFirst: Boolean = false,
    onRetryTracks: (() -> Unit)? = null,
    showsCatalog: Boolean = true,
    showsActiveTransport: Boolean = true,
    catalogContextID: String = artist,
    artistPageID: String? = null,
    videoSnapshot: ArtistVideoCatalogSnapshot? = null,
    onRetryVideos: (() -> Unit)? = null,
    onTrackSourceChanged: (() -> Unit)? = null,
    isArtistContextCurrent: () -> Boolean = { true },
) {
    val source = artistVideoCatalogBinding(videoSnapshot, model, onRetryVideos)
    val videos = source.snapshot.videos
    val pages by ArtistPagesStore.pages.collectAsStateWithLifecycle()
    val loading = source.snapshot.isLoading
    val failed = source.snapshot.failed
    val context = LocalContext.current
    val preview = rememberMusicPreviewSession()
    val playback by preview.state.collectAsStateWithLifecycle()
    var selected by remember(catalogContextID) { mutableStateOf<VideoHubItem?>(null) }
    var linkedTrack by remember(catalogContextID) { mutableStateOf<Track?>(null) }
    val selectionSaver = remember { listSaver<ArtistVideoSelection, String>(
        save = { listOf(it.id, it.url) }, restore = { ArtistVideoSelection().select(it.getOrElse(0) { "" }, it.getOrElse(1) { "" }) }) }
    var videoSelection by rememberSaveable(catalogContextID, stateSaver = selectionSaver) { mutableStateOf(ArtistVideoSelection()) }
    var trackLimit by rememberSaveable(catalogContextID) { mutableIntStateOf(4) }
    val workspaceSaver = remember(catalogContextID) { artistCatalogWorkspaceSaver(catalogContextID) }
    var workspace by rememberSaveable(catalogContextID, stateSaver = workspaceSaver) {
        mutableStateOf(ArtistCatalogWorkspaceState(catalogContextID))
    }
    var unavailableVideoTitle by remember(catalogContextID) { mutableStateOf<String?>(null) }
    val page = if (artistPageID != null) pages.singleOrNull { !it.isPlaceholder && it.slug == artistPageID }
        else ArtistPageCatalog.resolve(pages, artist)
    val catalogNames = page?.catalogArtistNames.orEmpty()
    val credited = remember(videos, artist, catalogNames, pages, artistPageID) {
        ArtistVideoCatalogViewModel.forArtist(videos, artist, catalogNames, pages, artistPageID) }
    val currentCredited = androidx.compose.runtime.rememberUpdatedState(credited)
    val currentTracks = androidx.compose.runtime.rememberUpdatedState(tracks)
    val currentContext = androidx.compose.runtime.rememberUpdatedState(catalogContextID)
    val currentTracksReady = androidx.compose.runtime.rememberUpdatedState(!tracksLoading && tracksError == null)
    val currentVideosReady = androidx.compose.runtime.rememberUpdatedState(!loading && !failed)
    val allowsArtistAction = { currentContext.value == catalogContextID && isArtistContextCurrent() }
    fun dismissVideo() { selected = null; linkedTrack = null }
    LaunchedEffect(tracks, currentTracksReady.value, credited, loading, failed, source.snapshot.revision) {
        videoSelection = videoSelection.reconcile(credited.map { it.id to it.openUrl }, settled = !loading && !failed)
        val opened = selected ?: return@LaunchedEffect
        if (loading || failed) return@LaunchedEffect
        val track = linkedTrack
        if (SongVideoHandoff.currentVideo(opened, credited) == null ||
            (track != null && currentTracksReady.value && SongVideoHandoff.resolve(opened, track, tracks, credited) == null)) {
            unavailableVideoTitle = opened.title
            dismissVideo()
        }
    }
    fun presentVideo(video: VideoHubItem, track: Track? = null) {
        if ((!artistContext || allowsArtistAction()) && selected == null) {
            val current = when {
                !currentVideosReady.value -> null
                track == null -> SongVideoHandoff.currentVideo(video, currentCredited.value)
                !currentTracksReady.value -> null
                else -> SongVideoHandoff.resolve(video, track, currentTracks.value, currentCredited.value)
            }
            if (current == null) unavailableVideoTitle = video.title
            else {
                unavailableVideoTitle = null
                videoSelection = videoSelection.select(current.id, current.openUrl)
                preview.pause(); onBeforeVideo()
                linkedTrack = track; selected = current
            }
        }
    }
    val activateTrack: (Track) -> Unit = { track ->
        val current = if (artistContext && allowsArtistAction())
            ArtistCatalogTrackSource.current(track, currentTracks.value, currentTracksReady.value)
            else track.takeUnless { artistContext }
        if (current == null && artistContext && allowsArtistAction()) onTrackSourceChanged?.invoke()
        if (current != null && MusicPreviewIdentity.hasPreview(current)) { onBeforeVideo(); preview.toggle(current, artist) }
    }
    val openOriginalTrack: (Track) -> Unit = { track ->
        val current = if (artistContext && allowsArtistAction())
            ArtistCatalogTrackSource.current(track, currentTracks.value, currentTracksReady.value)
            else track.takeUnless { artistContext }
        val destination = current?.let { if (artistContext) ArtistCatalogTrackSource.originalURL(it) else it.externalUrl }
        if (destination == null && artistContext && allowsArtistAction()) onTrackSourceChanged?.invoke()
        if (destination != null) {
            preview.pause()
            if (artistContext) { onBeforeVideo() }
            openExternalLink(context, destination)
        }
    }
    val focusedTrack = if (artistContext) ArtistCatalogTrackSource.focused(tracks, currentTracksReady.value, playback)
        else playback.track?.takeIf { playback.belongsTo(artist, tracks) } ?: tracks.firstOrNull()
    val trackWindow = if (artistContext) workspace.trackLimit else trackLimit
    val tracksContent: @Composable () -> Unit = {
        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            if (tracksLoading) {
                SkydownPremiumStatePanel(title = if (artistContext) stringResource(R.string.artist_workspace_loading_title) else "Songs werden geladen",
                    body = if (artistContext) stringResource(R.string.artist_workspace_loading_body) else "Die Songauswahl wird abgerufen. Es startet keine Wiedergabe.", loading = true)
            } else if (tracksError != null) {
                SkydownPremiumStatePanel(title = if (artistContext) stringResource(R.string.artist_workspace_error_title) else "Songs konnten nicht geladen werden",
                    body = if (artistContext) stringResource(R.string.artist_workspace_error_body) else tracksError + "\n\nDu kannst weiterhin die verknüpften Videos prüfen.",
                    actionLabel = if (onRetryTracks != null) stringResource(R.string.media_catalog_retry) else null,
                    onAction = onRetryTracks,
                    tone = SkydownFeedbackTone.Error)
            } else if (tracks.isNotEmpty()) {
                Text(stringResource(R.string.media_catalog_tracks), style = MaterialTheme.typography.titleMedium)
                tracks.take(if (artistContext) workspace.visibleTrackCount(tracks.size) else trackLimit).forEach { track ->
                    key(catalogContextID, track.trackId) {
                    val entry: @Composable () -> Unit = {
                        MusicPreviewSongRow(track = track, artist = artist,
                            requested = playback.isTrack(track) && playback.active,
                            playing = playback.isTrack(track) && playback.phase == MusicPreviewPhase.Playing,
                            failed = playback.isTrack(track) && playback.phase == MusicPreviewPhase.Failed,
                            paused = playback.isTrack(track) && playback.phase == MusicPreviewPhase.Paused,
                            onActivate = { activateTrack(track) },
                            onOpenOriginal = { openOriginalTrack(track) })
                    }
                    if (artistContext) {
                        entry()
                    } else {
                        MusicPlayerHero(preview, track, artist, { activateTrack(track) }, { openOriginalTrack(track) }, entry)
                    }
                    val related = SongVideoHandoff.relatedVideos(track, credited)
                    if (related.isNotEmpty()) MusicRelatedVideoPicker(related, selection = videoSelection) { video ->
                        presentVideo(video, track)
                    }
                    }
                }
                if (tracks.size > trackWindow) TextButton(onClick = {
                    if (artistContext) workspace = workspace.showMore(tracks.size)
                    else trackLimit = (trackLimit + 6).coerceAtMost(tracks.size)
                },
                    modifier = Modifier.heightIn(min = 48.dp)) {
                    Text(stringResource(if (artistContext) R.string.artist_workspace_more else R.string.music_tracks_more))
                }
                if (trackWindow > 4) TextButton(onClick = {
                    if (artistContext) workspace = workspace.showFewer() else trackLimit = 4
                }, modifier = Modifier.heightIn(min = 48.dp)) {
                    Text(stringResource(if (artistContext) R.string.artist_workspace_fewer else R.string.music_tracks_less))
                }
            } else {
                SkydownPremiumStatePanel(title = if (artistContext) stringResource(R.string.artist_workspace_empty_title) else "Keine Songs sichtbar",
                    body = if (artistContext) stringResource(R.string.artist_workspace_empty_body)
                        else "Für diese Auswahl werden gerade keine Songs angezeigt. Artist-Seite und Spotify bleiben verfügbar.")
            }
        }
    }
    val videosContent: @Composable () -> Unit = {
        ArtistVideoCatalogSection(artist = artist, videos = credited, loading = loading, failed = failed,
            catalogContextID = catalogContextID,
            selection = videoSelection,
            artistContext = artistContext, onRetry = source.retry, onOpenVideo = { presentVideo(it) })
    }
    Column(modifier = Modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingSection)) {
        if (showsActiveTransport && playback.track != null && !playback.belongsTo(artist, tracks)) ActiveMusicPreviewTransport()
        listeningStage?.invoke(MusicStageListeningState(
            track = focusedTrack,
            requested = focusedTrack != null && playback.isTrack(focusedTrack) && playback.active,
            playing = focusedTrack != null && playback.isTrack(focusedTrack) && playback.phase == MusicPreviewPhase.Playing,
            waiting = focusedTrack != null && playback.isTrack(focusedTrack) && playback.phase == MusicPreviewPhase.Loading,
            failed = focusedTrack != null && playback.isTrack(focusedTrack) && playback.phase == MusicPreviewPhase.Failed,
            paused = focusedTrack != null && playback.isTrack(focusedTrack) && playback.phase == MusicPreviewPhase.Paused,
            onActivate = { focusedTrack?.let(activateTrack) },
            onOpenOriginal = { focusedTrack?.let(openOriginalTrack) },
            onStop = preview::pause,
        ))
        afterListeningStage?.invoke()
        if (showsCatalog) {
            unavailableVideoTitle?.let { title ->
                SkydownPremiumStatePanel(title = stringResource(R.string.video_selection_unavailable_title),
                    body = "$title ist nicht mehr in dieser geladenen Artist-Auswahl verfügbar. Deine Filter bleiben erhalten.",
                    actionLabel = "Hinweis schließen", onAction = { unavailableVideoTitle = null })
            }
            if (artistContext) {
                ArtistCatalogWorkspace(state = workspace, onSelect = { workspace = workspace.select(it) },
                    songs = {
                        focusedTrack?.let { current ->
                            val presented = ArtistCatalogTrackSource.presentation(current)
                            MusicFocusWork(track = presented, artist = artist,
                                requested = playback.isTrack(current) && playback.active,
                                playing = playback.isTrack(current) && playback.phase == MusicPreviewPhase.Playing,
                                failed = playback.isTrack(current) && playback.phase == MusicPreviewPhase.Failed,
                                paused = playback.isTrack(current) && playback.phase == MusicPreviewPhase.Paused,
                                onActivate = { activateTrack(current) }, onOpenOriginal = { openOriginalTrack(current) })
                        }
                        tracksContent()
                    }, videos = videosContent)
            } else if (videosFirst) {
                videosContent()
                tracksContent()
            } else {
                tracksContent()
                videosContent()
            }
        }
    }
    selected?.let { video ->
        YouTubePlayerDialog(item = VideoYouTubeItem(id = video.id, title = video.title,
            subtitle = video.catalogSongTitle, url = video.openUrl),
            originArtist = if (artistContext) artist else "",
            onDismiss = ::dismissVideo, onOpenExternal = {
                if (!artistContext || allowsArtistAction()) { preview.pause(); openExternalLink(context, it) }
            })
    }
}
