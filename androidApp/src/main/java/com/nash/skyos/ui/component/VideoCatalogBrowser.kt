package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.size
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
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
import androidx.compose.ui.layout.onPlaced
import androidx.compose.ui.layout.positionInParent
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.model.VideoHubItem
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.data.ArtistPagesStore
import com.nash.skyos.ui.model.VideoCatalogArtistIndex
import com.nash.skyos.ui.model.VideoCatalogQuery
import com.nash.skyos.R
import kotlin.math.roundToInt

/** Bounded customer catalogue with the same metadata dimensions as iOS. */
@Composable
fun VideoCatalogBrowser(videos: List<VideoHubItem>, selectedId: String?,
    playerContent: @Composable () -> Unit = {},
    onRevealPlayer: (offsetPx: Int) -> Unit,
    onSelect: (VideoHubItem) -> Boolean) {
    val artistPages by ArtistPagesStore.pages.collectAsStateWithLifecycle()
    val artistIndex = remember(artistPages) { VideoCatalogArtistIndex(artistPages) }
    var query by rememberSaveable { mutableStateOf("") }
    var format by rememberSaveable { mutableStateOf("") }
    var artist by rememberSaveable { mutableStateOf("") }
    var artistPageID by rememberSaveable { mutableStateOf("") }
    var channel by rememberSaveable { mutableStateOf("") }
    var category by rememberSaveable { mutableStateOf("") }
    var song by rememberSaveable { mutableStateOf("") }
    var page by rememberSaveable { mutableIntStateOf(0) }
    var showsClips by rememberSaveable { mutableStateOf(false) }
    var showsFilters by rememberSaveable { mutableStateOf(false) }
    var playerOffsetPx by remember { mutableIntStateOf(0) }
    val detailFilterCount = listOf(format, artist.ifEmpty { artistPageID }, channel, song).count { it.isNotBlank() }
    SkydownResetOnRealChange(listOf(query, format, artist, artistPageID, channel, category, song).joinToString("\u0001")) { page = 0 }
    val results = remember(videos, artistIndex, query, format, artist, artistPageID, channel, category, song) {
        VideoCatalogQuery(query, channel, format, category, artist, song, artistPageID).results(videos, artistIndex)
    }
    val lastPage = ((results.size - 1).coerceAtLeast(0) / 6)
    LaunchedEffect(lastPage, videos.isNotEmpty()) { if (videos.isNotEmpty()) page = page.coerceIn(0, lastPage) }
    val current = page.coerceIn(0, lastPage)
    val showResults = { page = 0; showsClips = true }
    val resetFilters = { query = ""; format = ""; artist = ""; artistPageID = ""; channel = ""; category = ""; song = ""; showResults() }
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        if (videos.isNotEmpty()) {
        SkydownPremiumTextField(query, { query = it; showResults() }, label = stringResource(R.string.video_catalog_search),
            placeholderContent = { Text(stringResource(R.string.video_catalog_placeholder)) }, modifier = Modifier.fillMaxWidth())
        VideoCategoryRail(videos, category) { if (category != it) page = 0; category = it; showsClips = true }
        VideoDisclosureSection(title = stringResource(R.string.video_detail_filters) +
            (if (detailFilterCount > 0) " ($detailFilterCount)" else ""),
            expanded = showsFilters, onToggle = { showsFilters = !showsFilters }) {
        BoxWithConstraints(Modifier.fillMaxWidth()) {
            val columns = if (LocalDensity.current.fontScale >= 1.5f) 1 else
                ((maxWidth + 8.dp) / 153.dp).toInt().coerceAtLeast(1)
            val choices = buildList<Pair<String, @Composable () -> Unit>> {
                add("channel" to { BrowserChoice(stringResource(R.string.video_catalog_channel), channel, videos.map { VideoCatalogQuery.channel(it) }
                    .filter { it.isNotBlank() }.distinct().sorted().map { it to it }) { channel = it; showResults() } })
                add("format" to { BrowserChoice(stringResource(R.string.video_catalog_format), format,
                    listOf("videos" to stringResource(R.string.media_catalog_videos), "shorts" to stringResource(R.string.media_catalog_shorts),
                        "streams" to stringResource(R.string.video_catalog_streams))
                        .filter { option -> videos.any { it.catalogFormat == option.first } }) { format = it; showResults() } })
                val artists = artistIndex.options(videos.flatMap { VideoCatalogQuery.labels(it) }, artist, artistPageID)
                if (artists.isNotEmpty()) add("artist" to { BrowserChoice("Artist", artistIndex.selectionID(artist, artistPageID),
                    artists.map { it.id to it.title }) { selected ->
                    if (selected.isEmpty()) { artist = ""; artistPageID = "" }
                    else artists.firstOrNull { it.id == selected }?.let { option -> artist = option.artist; artistPageID = option.pageID }
                    showResults()
                } })
                val songs = videos.filter { it.catalogSongId.isNotBlank() }.distinctBy { it.catalogSongId }
                    .map { it.catalogSongId to it.catalogSongTitle.ifBlank { it.title } }.sortedBy { it.second }
                if (songs.isNotEmpty() || song.isNotEmpty()) add("song" to { BrowserChoice(stringResource(R.string.video_catalog_song_filter), song, songs) { song = it; showResults() } })
            }
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                choices.chunked(columns).forEach { row ->
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        row.forEach { (id, choice) -> key(id) { Box(Modifier.weight(1f)) { choice() } } }
                        repeat(columns - row.size) { Spacer(Modifier.weight(1f)) }
                    }
                }
            }
        }
        }
        VideoCatalogSummary(results.size, videos.size,
            filtered = VideoCatalogQuery(query, channel, format, category, artist, song, artistPageID).isActive, onReset = resetFilters)
        }
        Column(
            modifier = Modifier.onPlaced { playerOffsetPx = it.positionInParent().y.roundToInt() },
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
            content = { playerContent() },
        )
        if (videos.isNotEmpty()) {
        val expansionLabel = stringResource(if (showsClips) R.string.music_related_expanded else R.string.music_related_collapsed)
        TextButton(onClick = { showsClips = !showsClips }, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)
            .semantics { stateDescription = expansionLabel }) {
            Column(Modifier.weight(1f)) {
                Text(stringResource(R.string.video_selection_title), style = MaterialTheme.typography.titleMedium)
                videos.firstOrNull { it.id == selectedId }?.let { Text(it.title, style = MaterialTheme.typography.bodySmall) }
            }
            Icon(if (showsClips) Icons.Default.ExpandLess else Icons.Default.ExpandMore, contentDescription = null)
        }
        if (showsClips) {
        Column {
        results.drop(current * 6).take(6).forEach { video ->
            VideoClipSelectionRow(title = video.title, project = video.catalogChannel.ifBlank { video.projectName },
                selected = video.id == selectedId, identifier = "video.clip.select.${video.id}",
                onSelect = {
                    if (onSelect(video)) {
                        showsClips = false
                        onRevealPlayer(playerOffsetPx)
                    }
                })
        }
        if (results.isEmpty()) SkydownPremiumStatePanel(title = stringResource(R.string.media_catalog_no_results),
            body = stringResource(R.string.video_catalog_empty_hint), actionLabel = stringResource(R.string.media_catalog_reset),
            onAction = resetFilters, statusIndicator = {
                SkydownLottieAccent(SkydownLottieCue.Guidance, MaterialTheme.colorScheme.primary, Modifier.size(24.dp))
            })
        if (lastPage > 0) FlowRow(horizontalArrangement = Arrangement.spacedBy(12.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)) {
            TextButton(onClick = { page = current - 1 }, enabled = current > 0) { Text(stringResource(R.string.video_catalog_previous_page)) }
            Text("${current + 1} / ${lastPage + 1}")
            TextButton(onClick = { page = current + 1 }, enabled = current < lastPage) { Text(stringResource(R.string.video_catalog_next_page)) }
        }
        }
        }
        }
    }
}

@Composable
private fun BrowserChoice(title: String, value: String, options: List<Pair<String, String>>, onChange: (String) -> Unit) {
    var open by remember { mutableStateOf(false) }
    Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
        Text(title, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        Box {
        OutlinedButton(onClick = { open = true }, modifier = Modifier.fillMaxWidth().heightIn(min = 44.dp)) {
            Text(options.firstOrNull { it.first == value }?.second ?: stringResource(if (value.isEmpty())
                R.string.media_catalog_all else R.string.video_catalog_filter_unavailable), modifier = Modifier.weight(1f))
            Icon(Icons.Default.ExpandMore, contentDescription = null, modifier = Modifier.size(18.dp))
        }
        DropdownMenu(expanded = open, onDismissRequest = { open = false }) {
            DropdownMenuItem(text = { Text(stringResource(R.string.media_catalog_all)) }, onClick = { open = false; onChange("") })
            if (value.isNotEmpty() && options.none { it.first == value }) DropdownMenuItem(
                text = { Text(stringResource(R.string.video_catalog_filter_unavailable)) }, enabled = false, onClick = {})
            options.forEach { (id, label) -> DropdownMenuItem(text = { Text(label) }, onClick = { open = false; onChange(id) }) }
        }
        }
    }
}
