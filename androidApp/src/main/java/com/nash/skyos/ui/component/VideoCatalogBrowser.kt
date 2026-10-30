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
import androidx.compose.foundation.layout.padding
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
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.model.VideoHubItem
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.stateDescription

/** Bounded customer catalogue with the same metadata dimensions as iOS. */
@Composable
fun VideoCatalogBrowser(videos: List<VideoHubItem>, selectedId: String?,
    playerContent: @Composable () -> Unit = {}, onSelect: (VideoHubItem) -> Unit) {
    var query by rememberSaveable { mutableStateOf("") }
    var format by rememberSaveable { mutableStateOf("") }
    var artist by rememberSaveable { mutableStateOf("") }
    var channel by rememberSaveable { mutableStateOf("") }
    var category by rememberSaveable { mutableStateOf("") }
    var song by rememberSaveable { mutableStateOf("") }
    var page by rememberSaveable { mutableIntStateOf(0) }
    var showsClips by rememberSaveable { mutableStateOf(false) }
    var showsFilters by rememberSaveable { mutableStateOf(false) }
    val detailFilterCount = listOf(format, artist, channel, song).count { it.isNotBlank() }
    LaunchedEffect(query, format, artist, channel, category, song) { page = 0 }
    val results = videos.filter { video ->
        val text = "${video.title} ${video.catalogSongTitle} ${video.catalogArtists.joinToString()} ${video.notes}"
        com.nash.skyos.ui.model.VideoCatalogSearch.matches(query, text) &&
            (format.isBlank() || video.catalogFormat == format) &&
            (artist.isBlank() || artist in video.catalogArtists) &&
            (channel.isBlank() || video.catalogChannel.ifBlank { video.projectName } == channel) &&
            (category.isBlank() || video.catalogCategory == category) &&
            (song.isBlank() || video.catalogSongId == song)
    }
    val lastPage = ((results.size - 1).coerceAtLeast(0) / 6)
    val current = page.coerceIn(0, lastPage)
    SkydownCard {
        Text("Videos entdecken", style = MaterialTheme.typography.titleMedium)
        SkydownPremiumTextField(query, { query = it }, label = "Song, Artist oder Videotitel", modifier = Modifier.fillMaxWidth())
        VideoCategoryRail(videos, category) { category = it }
        VideoDisclosureSection(title = androidx.compose.ui.res.stringResource(com.nash.skyos.R.string.video_detail_filters) +
            (if (detailFilterCount > 0) " ($detailFilterCount)" else ""),
            expanded = showsFilters, onToggle = { showsFilters = !showsFilters }) {
        BoxWithConstraints(Modifier.fillMaxWidth()) {
            val columns = if (LocalDensity.current.fontScale >= 1.5f) 1 else
                ((maxWidth + 8.dp) / 153.dp).toInt().coerceAtLeast(1)
            val choices = buildList<Pair<String, @Composable () -> Unit>> {
                add("channel" to { BrowserChoice("Kanal", channel, videos.map { it.catalogChannel.ifBlank { it.projectName } }
                    .filter { it.isNotBlank() }.distinct().sorted().map { it to it }) { channel = it } })
                add("format" to { BrowserChoice("Format", format,
                    listOf("videos" to "Videos", "shorts" to "Shorts", "streams" to "Livestreams")
                        .filter { option -> videos.any { it.catalogFormat == option.first } }) { format = it } })
                val artists = videos.flatMap { it.catalogArtists }.distinct().sorted().map { it to it }
                if (artists.isNotEmpty()) add("artist" to { BrowserChoice("Artist", artist, artists) { artist = it } })
                val songs = videos.filter { it.catalogSongId.isNotBlank() }.distinctBy { it.catalogSongId }
                    .map { it.catalogSongId to it.catalogSongTitle.ifBlank { it.title } }.sortedBy { it.second }
                if (songs.isNotEmpty()) add("song" to { BrowserChoice("Song", song, songs) { song = it } })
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
        FlowRow(horizontalArrangement = Arrangement.spacedBy(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text("${results.size} / ${videos.size}", style = MaterialTheme.typography.bodySmall,
                modifier = Modifier.semantics { stateDescription = "${results.size} Treffer" })
            if (listOf(query, format, artist, channel, category, song).any { it.isNotBlank() }) {
                TextButton(onClick = { query = ""; format = ""; artist = ""; channel = ""; category = ""; song = ""; page = 0 }) { Text("Filter zurücksetzen") }
            }
        }
        playerContent()
        TextButton(onClick = { showsClips = !showsClips }, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)
            .semantics { stateDescription = if (showsClips) "Ausgeklappt" else "Eingeklappt" }) {
            Column(Modifier.weight(1f)) {
                Text("Film auswählen", style = MaterialTheme.typography.titleMedium)
                videos.firstOrNull { it.id == selectedId }?.let { Text(it.title, style = MaterialTheme.typography.bodySmall) }
            }
            Icon(if (showsClips) Icons.Default.ExpandLess else Icons.Default.ExpandMore, contentDescription = null)
        }
        if (showsClips) {
        Column {
        results.drop(current * 6).take(6).forEach { video ->
            TextButton(onClick = { showsClips = false; onSelect(video) }, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)
                .semantics { selected = video.id == selectedId }) {
                Column(Modifier.weight(1f)) {
                    Text(video.title)
                    if (video.catalogSongTitle.isNotBlank()) Text(video.catalogSongTitle,
                        style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
                if (video.id == selectedId) Icon(Icons.Default.CheckCircle, contentDescription = null,
                    modifier = Modifier.padding(start = 8.dp).size(20.dp))
            }
        }
        if (results.isEmpty()) Text("Keine passenden Videos.")
        if (lastPage > 0) FlowRow(horizontalArrangement = Arrangement.spacedBy(12.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)) {
            TextButton(onClick = { page = current - 1 }, enabled = current > 0) { Text("Zurück") }
            Text("${current + 1} / ${lastPage + 1}")
            TextButton(onClick = { page = current + 1 }, enabled = current < lastPage) { Text("Weiter") }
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
            Text(options.firstOrNull { it.first == value }?.second ?: "Alle", modifier = Modifier.weight(1f))
            Icon(Icons.Default.ExpandMore, contentDescription = null, modifier = Modifier.size(18.dp))
        }
        DropdownMenu(expanded = open, onDismissRequest = { open = false }) {
            DropdownMenuItem(text = { Text("Alle") }, onClick = { open = false; onChange("") })
            options.forEach { (id, label) -> DropdownMenuItem(text = { Text(label) }, onClick = { open = false; onChange(id) }) }
        }
        }
    }
}
