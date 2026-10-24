package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import kotlinx.coroutines.delay
import com.nash.skyos.R
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.ui.model.VideoHubItem
import com.nash.skyos.ui.model.VideoYouTubeItem
import com.nash.skyos.ui.screen.openExternalLink
import com.nash.skyos.ui.viewmodel.ArtistVideoCatalogViewModel
import com.skydown.shared.model.Track

/** Shared music/artist catalogue. Firebase reads remain owned by the feature model. */
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun ArtistMusicVideoCatalog(
    artist: String,
    tracks: List<Track> = emptyList(),
    tracksLoading: Boolean = false,
    tracksError: String? = null,
    onBeforeVideo: () -> Unit = {},
    model: ArtistVideoCatalogViewModel = viewModel(),
) {
    val videos by model.videos.collectAsStateWithLifecycle()
    val loading by model.isLoading.collectAsStateWithLifecycle()
    val failed by model.loadFailed.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val preview = remember(context) {
        com.nash.skyos.data.createSkydownMediaPlayer(context, com.nash.skyos.data.SkydownMediaAudio.Music)
    }
    var previewTrack by remember { mutableStateOf<Int?>(null) }
    var playing by remember { mutableStateOf(false) }
    var waiting by remember { mutableStateOf(false) }
    var playbackFailed by remember { mutableStateOf(false) }
    DisposableEffect(preview) {
        val listener = object : androidx.media3.common.Player.Listener {
            override fun onIsPlayingChanged(isPlaying: Boolean) { playing = isPlaying }
            override fun onPlaybackStateChanged(state: Int) {
                waiting = state == androidx.media3.common.Player.STATE_BUFFERING
                if (state == androidx.media3.common.Player.STATE_ENDED) previewTrack = null
            }
            override fun onPlayerError(error: androidx.media3.common.PlaybackException) {
                playbackFailed = true; waiting = false
            }
        }
        preview.addListener(listener)
        onDispose { preview.removeListener(listener); preview.release() }
    }
    androidx.lifecycle.compose.LifecycleEventEffect(androidx.lifecycle.Lifecycle.Event.ON_STOP) {
        preview.pause(); previewTrack = null
    }
    LaunchedEffect(artist) { preview.pause(); previewTrack = null }
    LaunchedEffect(previewTrack, waiting, playing) {
        if (previewTrack != null && waiting && !playing) {
            delay(15_000)
            if (preview.playbackState == androidx.media3.common.Player.STATE_BUFFERING && !preview.isPlaying) {
                preview.pause()
                waiting = false
                playbackFailed = true
            }
        }
    }
    var selected by remember(artist) { mutableStateOf<VideoHubItem?>(null) }
    var search by rememberSaveable(artist) { mutableStateOf("") }
    var limit by rememberSaveable(artist) { mutableIntStateOf(6) }
    var trackLimit by rememberSaveable(artist) { mutableIntStateOf(4) }
    var format by rememberSaveable(artist) { mutableStateOf("") }
    var category by rememberSaveable(artist) { mutableStateOf("") }
    var categoryMenu by remember(artist) { mutableStateOf(false) }
    val credited = remember(videos, artist) { ArtistVideoCatalogViewModel.forArtist(videos, artist) }
    val categories = credited.map { it.catalogCategory.trim() }.filter { it.isNotEmpty() }.distinct().sorted()
    LaunchedEffect(categories) { if (category.isNotBlank() && category !in categories) category = "" }
    val groups = credited.groupBy { it.catalogSongId.ifBlank { "video:${it.id}" } }
        .values.sortedBy { it.first().catalogSongTitle.ifBlank { it.first().title }.lowercase() }
    val results = groups.map { group -> group.filter { video ->
        (format.isBlank() || video.catalogFormat == format) &&
            (category.isBlank() || video.catalogCategory.trim() == category) &&
            com.nash.skyos.ui.model.VideoCatalogSearch.matches(search,
                "${group.first().catalogSongTitle.ifBlank { group.first().title }} ${video.title} ${video.catalogArtists.joinToString()}")
    } }.filter { it.isNotEmpty() }
    val openVideo: (VideoHubItem) -> Unit = {
        preview.pause(); previewTrack = null; onBeforeVideo(); selected = it
    }

    SkydownCard(modifier = Modifier.fillMaxWidth()) {
        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            if (tracksLoading) {
                Text(stringResource(R.string.media_catalog_tracks_loading))
                CircularProgressIndicator()
            } else if (tracksError != null) {
                Text(tracksError, color = MaterialTheme.colorScheme.error)
            } else if (tracks.isNotEmpty()) {
                Text(stringResource(R.string.media_catalog_tracks), style = MaterialTheme.typography.titleMedium)
                tracks.take(trackLimit).forEach { track ->
                    MusicPreviewSongRow(track = track, artist = artist,
                        requested = previewTrack == track.trackId,
                        playing = previewTrack == track.trackId && playing,
                        waiting = previewTrack == track.trackId && waiting,
                        failed = previewTrack == track.trackId && playbackFailed,
                        onActivate = {
                            if (previewTrack == track.trackId && !playbackFailed) {
                                preview.pause(); previewTrack = null
                            } else {
                                val url = track.previewUrl
                                if (!url.isNullOrBlank() && url.startsWith("https://")) {
                                    onBeforeVideo()
                                    playbackFailed = false
                                    waiting = true
                                    preview.setMediaItem(androidx.media3.common.MediaItem.fromUri(url))
                                    preview.prepare(); preview.play(); previewTrack = track.trackId
                                }
                            }
                        }, onOpenOriginal = {
                            preview.pause(); previewTrack = null
                            track.externalUrl?.let { openExternalLink(context, it) }
                        })
                    val related = credited.filter {
                        it.catalogSongTitle.isNotBlank() && ArtistVideoCatalogViewModel.key(it.catalogSongTitle) ==
                            ArtistVideoCatalogViewModel.key(track.trackName)
                    }
                    if (related.isNotEmpty()) RelatedVideoMenu(related, openVideo)
                }
                if (tracks.size > trackLimit) TextButton(onClick = { trackLimit = (trackLimit + 6).coerceAtMost(tracks.size) },
                    modifier = Modifier.heightIn(min = 48.dp)) {
                    Text(stringResource(R.string.music_tracks_more))
                }
                if (trackLimit > 4) TextButton(onClick = { trackLimit = 4 }, modifier = Modifier.heightIn(min = 48.dp)) {
                    Text(stringResource(R.string.music_tracks_less))
                }
            }
            Text(stringResource(R.string.media_catalog_title), style = MaterialTheme.typography.titleMedium)
            when {
                loading -> CircularProgressIndicator()
                failed -> {
                    Text(stringResource(R.string.media_catalog_failed))
                    TextButton(onClick = model::reload) { Text(stringResource(R.string.media_catalog_retry)) }
                }
                groups.isEmpty() -> Text(stringResource(R.string.media_catalog_empty))
                else -> {
                    SkydownPremiumTextField(value = search, onValueChange = { search = it; limit = 6 },
                        label = stringResource(R.string.media_catalog_search), modifier = Modifier.fillMaxWidth())
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        FilterChip(selected = format == "", onClick = { format = ""; limit = 6 }, label = { Text(stringResource(R.string.media_catalog_all)) }, modifier = Modifier.heightIn(min = 48.dp))
                        FilterChip(selected = format == "videos", onClick = { format = "videos"; limit = 6 }, label = { Text(stringResource(R.string.media_catalog_videos)) }, modifier = Modifier.heightIn(min = 48.dp))
                        FilterChip(selected = format == "shorts", onClick = { format = "shorts"; limit = 6 }, label = { Text(stringResource(R.string.media_catalog_shorts)) }, modifier = Modifier.heightIn(min = 48.dp))
                    }
                    if (categories.isNotEmpty()) Column {
                        OutlinedButton(onClick = { categoryMenu = true }, modifier = Modifier.fillMaxWidth()) {
                            Text(if (category.isBlank()) stringResource(R.string.media_catalog_all_categories) else mediaCatalogCategoryLabel(category))
                        }
                        DropdownMenu(expanded = categoryMenu, onDismissRequest = { categoryMenu = false }) {
                            DropdownMenuItem(text = { Text(stringResource(R.string.media_catalog_all_categories)) }, onClick = {
                                category = ""; limit = 6; categoryMenu = false
                            })
                            categories.forEach { value ->
                                DropdownMenuItem(text = { Text(mediaCatalogCategoryLabel(value)) }, onClick = {
                                    category = value; limit = 6; categoryMenu = false
                                })
                            }
                        }
                    }
                    results.take(limit).forEach { group ->
                        Text(group.first().catalogSongTitle.ifBlank { group.first().title },
                            style = MaterialTheme.typography.titleSmall)
                        RelatedVideoMenu(group, openVideo)
                    }
                    Text(pluralStringResource(R.plurals.media_catalog_results, results.size, results.size), style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant)
                    if (results.isEmpty()) {
                        Text(stringResource(R.string.media_catalog_no_results))
                        TextButton(onClick = { search = ""; format = ""; category = ""; limit = 6 },
                            modifier = Modifier.heightIn(min = 48.dp)) { Text(stringResource(R.string.media_catalog_reset)) }
                    }
                    if (results.size > limit) TextButton(onClick = { limit += 6 }) { Text(stringResource(R.string.media_catalog_more)) }
                }
            }
        }
    }
    selected?.let { video ->
        YouTubePlayerDialog(item = VideoYouTubeItem(id = video.id, title = video.title,
            subtitle = video.catalogSongTitle, url = video.openUrl),
            onDismiss = { selected = null }, onOpenExternal = { openExternalLink(context, it) })
    }
}

@Composable
private fun RelatedVideoMenu(videos: List<VideoHubItem>, onSelect: (VideoHubItem) -> Unit) {
    var expanded by remember(videos.map { it.id }) { mutableStateOf(false) }
    Column {
        TextButton(onClick = { if (videos.size == 1) onSelect(videos.first()) else expanded = true },
            modifier = Modifier.heightIn(min = 48.dp)) {
            Text(if (videos.size == 1) stringResource(R.string.media_catalog_watch)
                else pluralStringResource(R.plurals.media_catalog_related, videos.size, videos.size))
        }
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            videos.forEach { video -> DropdownMenuItem(text = { Text(video.title) },
                onClick = { expanded = false; onSelect(video) }) }
        }
    }
}
