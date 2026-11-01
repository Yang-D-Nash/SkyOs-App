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
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.ui.model.VideoHubItem
import com.nash.skyos.ui.model.VideoYouTubeItem
import com.nash.skyos.ui.screen.openExternalLink
import com.nash.skyos.ui.viewmodel.ArtistVideoCatalogViewModel
import com.skydown.shared.model.Track
import com.nash.skyos.ui.model.MusicPreviewIdentity
import com.nash.skyos.ui.model.MusicPreviewPhase

/** Shared music/artist catalogue. Firebase reads remain owned by the feature model. */
@Composable
fun ArtistMusicVideoCatalog(
    artist: String,
    tracks: List<Track> = emptyList(),
    tracksLoading: Boolean = false,
    tracksError: String? = null,
    onBeforeVideo: () -> Unit = {},
    model: ArtistVideoCatalogViewModel = viewModel(),
    listeningStage: (@Composable (MusicStageListeningState) -> Unit)? = null,
    afterListeningStage: (@Composable () -> Unit)? = null,
    artistContext: Boolean = false,
    videosFirst: Boolean = false,
    onRetryTracks: (() -> Unit)? = null,
    showsCatalog: Boolean = true,
    showsActiveTransport: Boolean = true,
) {
    val videos by model.videos.collectAsStateWithLifecycle()
    val loading by model.isLoading.collectAsStateWithLifecycle()
    val failed by model.loadFailed.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val preview = rememberMusicPreviewSession()
    val playback by preview.state.collectAsStateWithLifecycle()
    var selected by remember(artist) { mutableStateOf<VideoHubItem?>(null) }
    var trackLimit by rememberSaveable(artist) { mutableIntStateOf(4) }
    var unavailableVideoTitle by remember(artist) { mutableStateOf<String?>(null) }
    val credited = remember(videos, artist) { ArtistVideoCatalogViewModel.forArtist(videos, artist) }
    LaunchedEffect(credited.map { it.id }, loading, failed) {
        val opened = selected
        if (!loading && !failed && opened != null && credited.none { it.id == opened.id }) {
            unavailableVideoTitle = opened.title
            selected = null
        }
    }
    val openVideo: (VideoHubItem) -> Unit = {
        unavailableVideoTitle = null
        preview.pause(); onBeforeVideo(); selected = it
    }
    val activateTrack: (Track) -> Unit = { track ->
        if (MusicPreviewIdentity.hasPreview(track)) { onBeforeVideo(); preview.toggle(track, artist) }
    }
    val openOriginalTrack: (Track) -> Unit = { track ->
        preview.pause()
        track.externalUrl?.let { openExternalLink(context, it) }
    }
    val focusedTrack = playback.track?.takeIf { playback.belongsTo(artist, tracks) } ?: tracks.firstOrNull()

    val tracksContent: @Composable () -> Unit = {
        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            if (tracksLoading) {
                SkydownPremiumStatePanel(title = "Songs werden geladen", body = "Die Songauswahl wird abgerufen. Es startet keine Wiedergabe.", loading = true)
            } else if (tracksError != null) {
                SkydownPremiumStatePanel(title = "Songs konnten nicht geladen werden", body = tracksError + "\n\nDu kannst weiterhin die verknüpften Videos prüfen.",
                    actionLabel = if (onRetryTracks != null) stringResource(R.string.media_catalog_retry) else null,
                    onAction = onRetryTracks,
                    tone = SkydownFeedbackTone.Error)
            } else if (tracks.isNotEmpty()) {
                Text(stringResource(R.string.media_catalog_tracks), style = MaterialTheme.typography.titleMedium)
                tracks.take(trackLimit).forEach { track ->
                    key(artist, track.trackId) {
                    MusicPreviewSongRow(track = track, artist = artist,
                        requested = playback.isTrack(track) && playback.active,
                        playing = playback.isTrack(track) && playback.phase == MusicPreviewPhase.Playing,
                        waiting = playback.isTrack(track) && playback.phase == MusicPreviewPhase.Loading,
                        failed = playback.isTrack(track) && playback.phase == MusicPreviewPhase.Failed,
                        paused = playback.isTrack(track) && playback.phase == MusicPreviewPhase.Paused,
                        onActivate = { activateTrack(track) },
                        onOpenOriginal = { openOriginalTrack(track) })
                    val related = credited.filter {
                        it.catalogSongTitle.isNotBlank() && ArtistVideoCatalogViewModel.key(it.catalogSongTitle) ==
                            ArtistVideoCatalogViewModel.key(track.trackName)
                    }
                    if (related.isNotEmpty()) MusicRelatedVideoPicker(related, openVideo)
                    }
                }
                if (tracks.size > trackLimit) TextButton(onClick = { trackLimit = (trackLimit + 6).coerceAtMost(tracks.size) },
                    modifier = Modifier.heightIn(min = 48.dp)) {
                    Text(stringResource(R.string.music_tracks_more))
                }
                if (trackLimit > 4) TextButton(onClick = { trackLimit = 4 }, modifier = Modifier.heightIn(min = 48.dp)) {
                    Text(stringResource(R.string.music_tracks_less))
                }
            } else {
                SkydownPremiumStatePanel(title = "Keine Songs sichtbar",
                    body = "Für diese Auswahl werden gerade keine Songs angezeigt. Artist-Seite und Spotify bleiben verfügbar.")
            }
        }
    }
    val videosContent: @Composable () -> Unit = {
        ArtistVideoCatalogSection(artist = artist, videos = credited, loading = loading, failed = failed,
            artistContext = artistContext, onRetry = model::reload, onOpenVideo = openVideo)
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
                SkydownPremiumStatePanel(title = "Video nicht mehr im Katalog",
                    body = "$title ist nicht mehr in dieser geladenen Artist-Auswahl verfügbar. Deine Filter bleiben erhalten.",
                    actionLabel = "Hinweis schließen", onAction = { unavailableVideoTitle = null })
            }
            if (videosFirst) {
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
            onDismiss = { selected = null }, onOpenExternal = { preview.pause(); openExternalLink(context, it) })
    }
}
