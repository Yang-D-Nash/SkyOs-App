package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.model.VideoCatalogMetadata
import com.nash.skyos.ui.model.VideoHubItem
import com.nash.skyos.ui.model.catalogMetadata

@Composable
fun VideoCatalogEditor(value: VideoCatalogMetadata, videos: List<VideoHubItem>, onChange: (VideoCatalogMetadata) -> Unit) {
    var expanded by remember { mutableStateOf(false) }
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        TextButton(onClick = { expanded = !expanded }) { Text(if (expanded) "Katalog-Zuordnung −" else "Katalog-Zuordnung +") }
        if (expanded) {
            val songs = videos.filter { it.catalogSongId.isNotBlank() }.distinctBy { it.catalogSongId }
                .sortedBy { it.catalogSongTitle }
            var menu by remember { mutableStateOf(false) }
            Box {
                OutlinedButton(onClick = { menu = true }) { Text(value.songTitle.ifBlank { "Song zuordnen" }) }
                DropdownMenu(expanded = menu, onDismissRequest = { menu = false }) {
                    DropdownMenuItem(text = { Text("Zuordnung aufheben") }, onClick = {
                        menu = false; onChange(value.copy(songId = "", songTitle = ""))
                    })
                    songs.forEach { song -> DropdownMenuItem(text = { Text(song.catalogSongTitle.ifBlank { song.title }) },
                        onClick = { menu = false; onChange(value.copy(songId = song.catalogSongId,
                            songTitle = song.catalogSongTitle, artists = song.catalogArtists)) }) }
                }
            }
            SkydownPremiumTextField(value = value.channel, onValueChange = { onChange(value.copy(channel = it)) },
                label = "Kanal", modifier = Modifier.fillMaxWidth())
            SkydownPremiumTextField(value = value.songTitle, onValueChange = { onChange(value.copy(songTitle = it)) },
                label = "Songtitel (optional)", modifier = Modifier.fillMaxWidth())
            SkydownPremiumTextField(value = value.artists.joinToString(", "),
                onValueChange = { onChange(value.copy(artists = it.split(","))) },
                label = "Artists, mit Komma getrennt", modifier = Modifier.fillMaxWidth())
            CatalogChoice("Format", value.format, listOf("" to "Nicht zugeordnet", "videos" to "Video",
                "shorts" to "Short", "streams" to "Livestream")) { onChange(value.copy(format = it)) }
            CatalogChoice("Kategorie", value.category, listOf("" to "Nicht zugeordnet", "music" to "Musik",
                "performance" to "Live & Performance", "backstage" to "Behind the Scenes", "film" to "Film & Projekte")) {
                onChange(value.copy(category = it))
            }
            Text("Die Zuordnung dient dem Katalog. Sie vergibt keine Kontorechte.", style = MaterialTheme.typography.bodySmall)
        }
    }
}

@Composable
private fun CatalogChoice(label: String, value: String, choices: List<Pair<String, String>>, onChange: (String) -> Unit) {
    var open by remember { mutableStateOf(false) }
    Box {
        OutlinedButton(onClick = { open = true }) { Text("$label: ${choices.firstOrNull { it.first == value }?.second.orEmpty()}") }
        DropdownMenu(expanded = open, onDismissRequest = { open = false }) {
            choices.forEach { (id, title) -> DropdownMenuItem(text = { Text(title) }, onClick = { open = false; onChange(id) }) }
        }
    }
}
