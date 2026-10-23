package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.model.VideoHubItem
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.ui.Alignment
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
    LaunchedEffect(query, format, artist, channel, category, song) { page = 0 }
    val results = videos.filter { video ->
        val text = "${video.title} ${video.catalogSongTitle} ${video.catalogArtists.joinToString()} ${video.notes}"
        query.split(" ").all { text.contains(it, ignoreCase = true) } &&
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
        androidx.compose.foundation.lazy.LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            item { BrowserChoice("Format", format, listOf("videos" to "Videos", "shorts" to "Shorts", "streams" to "Livestreams")) { format = it } }
            item { BrowserChoice("Artist", artist, videos.flatMap { it.catalogArtists }.distinct().sorted().map { it to it }) { artist = it } }
            item { BrowserChoice("Kanal", channel, videos.map { it.catalogChannel.ifBlank { it.projectName } }.filter { it.isNotBlank() }.distinct().sorted().map { it to it }) { channel = it } }
            item { BrowserChoice("Kategorie", category, videos.map { it.catalogCategory.trim() }.filter { it.isNotEmpty() }.distinct().sorted().map {
                it to when (it) { "music" -> "Musik"; "performance" -> "Live & Performance"; "backstage" -> "Behind the Scenes"; "film" -> "Film & Projekte"; else -> it }
            }) { category = it } }
            item { BrowserChoice("Song", song, videos.filter { it.catalogSongId.isNotBlank() }.distinctBy { it.catalogSongId }.map { it.catalogSongId to it.catalogSongTitle.ifBlank { it.title } }.sortedBy { it.second }) { song = it } }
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
        Text("${results.size} / ${videos.size}", style = MaterialTheme.typography.bodySmall)
        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            TextButton(onClick = { query = ""; format = ""; artist = ""; channel = ""; category = ""; song = ""; page = 0 }) { Text("Zurücksetzen") }
        }
    }
}

@Composable
private fun BrowserChoice(title: String, value: String, options: List<Pair<String, String>>, onChange: (String) -> Unit) {
    var open by remember { mutableStateOf(false) }
    Box {
        OutlinedButton(onClick = { open = true }) { Text("$title: ${options.firstOrNull { it.first == value }?.second ?: "Alle"}") }
        DropdownMenu(expanded = open, onDismissRequest = { open = false }) {
            DropdownMenuItem(text = { Text("Alle") }, onClick = { open = false; onChange("") })
            options.forEach { (id, label) -> DropdownMenuItem(text = { Text(label) }, onClick = { open = false; onChange(id) }) }
        }
    }
}
