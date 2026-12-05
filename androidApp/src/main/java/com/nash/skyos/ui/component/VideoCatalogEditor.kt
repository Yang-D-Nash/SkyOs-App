package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.GridView
import androidx.compose.material3.Icon
import androidx.compose.ui.Alignment
import androidx.compose.foundation.layout.size
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.expandVertically
import androidx.compose.animation.shrinkVertically
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.model.VideoCatalogMetadata
import com.nash.skyos.ui.model.VideoHubItem
import com.nash.skyos.ui.theme.skydownIsDarkPalette
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

@Composable
fun VideoCatalogEditor(value: VideoCatalogMetadata, videos: List<VideoHubItem>, onChange: (VideoCatalogMetadata) -> Unit) {
    var expanded by rememberSaveable { mutableStateOf(false) }
    val reduceMotion = rememberSkydownReduceMotion()
    val accent = SkydownAtmosphereWorld.Video.palette(MaterialTheme.colorScheme.skydownIsDarkPalette()).key
    Column(Modifier.fillMaxWidth().testTag("video.catalog.editor")
        .skydownPanelSurface(accent = accent, cornerRadius = SkydownUiTokens.elevatedPanelRadius,
            appearance = SkydownPanelAppearance.Quiet).padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        TextButton(onClick = { expanded = !expanded }, modifier = Modifier.fillMaxWidth()
            .heightIn(min = 48.dp).semantics { stateDescription = if (expanded) "Ausgeklappt" else "Eingeklappt" }) {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Icon(Icons.Default.GridView, contentDescription = null, modifier = Modifier.size(20.dp))
                Text(stringResource(R.string.video_catalog_editor_catalog_assignment), modifier = Modifier.weight(1f))
                SkydownAnimatedIcon(if (expanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore, contentDescription = null)
            }
        }
        AnimatedVisibility(expanded, enter = expandVertically(animationSpec = skydownTween(if (reduceMotion) 0 else SkydownMotionTokens.statusEnterDurationMillis)),
            exit = shrinkVertically(animationSpec = skydownTween(if (reduceMotion) 0 else SkydownMotionTokens.statusEnterDurationMillis))) {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Text(stringResource(R.string.video_catalog_editor_local_assignment_save_via), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                val songs = videos.filter { it.catalogSongId.isNotBlank() }.distinctBy { it.catalogSongId }
                    .sortedBy { it.catalogSongTitle }
                if (songs.isNotEmpty() || value.songId.isNotBlank()) {
                    val choices = listOf("" to "Nicht zugeordnet") + songs.map { it.catalogSongId to it.catalogSongTitle.ifBlank { it.title.ifBlank { it.catalogSongId } } } +
                        if (value.songId.isNotBlank() && songs.none { it.catalogSongId == value.songId }) listOf(value.songId to value.songTitle.ifBlank { value.songId }) else emptyList()
                    SkydownEditorChoiceField("Song", value.songId, choices) { id ->
                        if (id.isBlank()) onChange(value.copy(songId = ""))
                        else songs.firstOrNull { it.catalogSongId == id }?.let { song ->
                            onChange(value.copy(songId = song.catalogSongId, songTitle = song.catalogSongTitle, artists = song.catalogArtists))
                        }
                    }
                }
                SkydownPremiumTextField(value = value.channel, onValueChange = { onChange(value.copy(channel = it)) },
                    label = "Kanal", modifier = Modifier.fillMaxWidth())
                SkydownEditorChoiceField("Format", value.format, listOf("" to "Nicht zugeordnet", "videos" to "Video",
                    "shorts" to "Short", "streams" to "Livestream")) { onChange(value.copy(format = it)) }
                SkydownEditorChoiceField("Kategorie", value.category, listOf("" to "Nicht zugeordnet", "music" to "Musik",
                    "performance" to "Live & Performance", "backstage" to "Behind the Scenes", "film" to "Film & Projekte")) {
                    onChange(value.copy(category = it))
                }
                SkydownPremiumTextField(value = value.artists.joinToString(", "),
                    onValueChange = { onChange(value.copy(artists = it.split(","))) },
                    label = stringResource(R.string.video_catalog_artists), modifier = Modifier.fillMaxWidth())
                SkydownPremiumTextField(value = value.songTitle, onValueChange = { onChange(value.copy(songTitle = it)) },
                    label = stringResource(R.string.video_catalog_song), modifier = Modifier.fillMaxWidth())
                Text(stringResource(R.string.video_catalog_editor_the_assignment_is_for), style = MaterialTheme.typography.bodySmall)
            }
        }
    }
}
