package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.FilterChip
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.model.VideoCatalogSearch
import com.nash.skyos.ui.model.VideoHubItem

/** Loaded public artist links only. The caller retains the existing catalog/model/player owner. */
@OptIn(ExperimentalLayoutApi::class)
@Composable
internal fun ArtistVideoCatalogSection(
    artist: String,
    videos: List<VideoHubItem>,
    loading: Boolean,
    failed: Boolean,
    artistContext: Boolean,
    onRetry: () -> Unit,
    onOpenVideo: (VideoHubItem) -> Unit,
    catalogContextID: String = artist,
) {
    var search by rememberSaveable(catalogContextID) { mutableStateOf("") }
    var limit by rememberSaveable(catalogContextID) { mutableIntStateOf(6) }
    var format by rememberSaveable(catalogContextID) { mutableStateOf("") }
    var category by rememberSaveable(catalogContextID) { mutableStateOf("") }
    val availableCategories = listOf("music", "performance", "backstage", "film").filter { value ->
        videos.any { it.catalogCategory.trim() == value }
    }
    // A single category cannot narrow the list. Keep an active filter clearable if data shrinks.
    val showsCategoryPicker = availableCategories.size > 1 || category.isNotBlank()
    var categoryMenu by remember(catalogContextID, showsCategoryPicker) { mutableStateOf(false) }
    val categories = (availableCategories + category).filter { it.isNotEmpty() }.distinct()
    val availableFormats = listOf("videos", "shorts", "streams").filter { value ->
        videos.any { it.catalogFormat.trim() == value }
    }
    val showsFormatChoice = availableFormats.size > 1 || format.isNotBlank()
    val formats = (availableFormats + format).filter { it.isNotEmpty() }.distinct()
    val hasActiveFilters = search.isNotBlank() || format.isNotBlank() || category.isNotBlank()
    val resetFilters: () -> Unit = { search = ""; format = ""; category = ""; limit = 6 }
    val groups = videos.groupBy { it.catalogSongId.ifBlank { "video:${it.id}" } }
        .values.map { group -> group.sortedWith(compareBy<VideoHubItem> { it.catalogFormat.trim() == "shorts" }
            .thenByDescending { it.createdAtMillis }.thenBy { it.id }) }
        .sortedBy { it.first().catalogSongTitle.ifBlank { it.first().title }.lowercase() }
    val results = groups.map { group -> group.filter { video ->
        (format.isBlank() || video.catalogFormat.trim() == format) &&
            (category.isBlank() || video.catalogCategory.trim() == category) &&
            VideoCatalogSearch.matches(search,
                "${group.first().catalogSongTitle.ifBlank { group.first().title }} ${video.title} ${video.catalogArtists.joinToString()}")
    } }.filter { it.isNotEmpty() }
    val categoryLabel = if (category.isBlank()) stringResource(R.string.media_catalog_all_categories)
        else mediaCatalogCategoryLabel(category)
    val categoryCount = if (category.isBlank()) videos.size else videos.count { it.catalogCategory.trim() == category }

    Column(modifier = Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(10.dp)) {
        Text(text = if (artistContext) "Videos von $artist" else stringResource(R.string.media_catalog_title),
            style = MaterialTheme.typography.titleLarge, modifier = Modifier.semantics { heading() })
        if (artistContext) Text(
            text = stringResource(R.string.artist_catalog_context),
            style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
        when {
            loading -> SkydownPremiumStatePanel(title = "Songs & Videos werden geladen",
                body = "Die Verknüpfungen werden abgerufen. Es startet keine Wiedergabe.", loading = true)
            failed -> SkydownPremiumStatePanel(title = stringResource(R.string.media_catalog_failed),
                body = "Prüfe deine Verbindung. Erneut laden ruft nur den Katalog ab und startet keine Wiedergabe.",
                actionLabel = stringResource(R.string.media_catalog_retry), onAction = onRetry,
                tone = SkydownFeedbackTone.Error)
            else -> {
                if (showsCategoryPicker) {
                    Column {
                        OutlinedButton(onClick = { categoryMenu = true }, modifier = Modifier.fillMaxWidth()
                            .heightIn(min = 48.dp).testTag("artist.catalog.category")) {
                            Text("$categoryLabel ($categoryCount)")
                        }
                        DropdownMenu(expanded = categoryMenu, onDismissRequest = { categoryMenu = false }) {
                            DropdownMenuItem(text = { Text("${stringResource(R.string.media_catalog_all_categories)} (${videos.size})") },
                                onClick = { category = ""; limit = 6; categoryMenu = false })
                            categories.forEach { value ->
                                val count = videos.count { it.catalogCategory.trim() == value }
                                DropdownMenuItem(text = { Text("${mediaCatalogCategoryLabel(value)} ($count)") },
                                    onClick = { category = value; limit = 6; categoryMenu = false })
                            }
                        }
                    }
                }
                if (videos.isNotEmpty() || search.isNotBlank()) {
                    SkydownPremiumTextField(value = search, onValueChange = { search = it; limit = 6 },
                        label = stringResource(R.string.media_catalog_search), modifier = Modifier.fillMaxWidth())
                }
                if (showsFormatChoice) {
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        FilterChip(selected = format == "", onClick = { format = ""; limit = 6 },
                            label = { Text(stringResource(R.string.media_catalog_all)) }, modifier = Modifier.heightIn(min = 48.dp))
                        formats.forEach { value ->
                            val label = when (value) {
                                "videos" -> stringResource(R.string.media_catalog_videos)
                                "shorts" -> stringResource(R.string.media_catalog_shorts)
                                "streams" -> stringResource(R.string.artist_catalog_live)
                                else -> value
                            }
                            FilterChip(selected = format == value, onClick = { format = value; limit = 6 },
                                label = { Text(label) }, modifier = Modifier.heightIn(min = 48.dp))
                        }
                    }
                }
                if (hasActiveFilters && results.isNotEmpty()) {
                    TextButton(onClick = resetFilters, modifier = Modifier.heightIn(min = 48.dp)) {
                        Text(stringResource(R.string.media_catalog_reset))
                    }
                }
                if (videos.isEmpty()) {
                    SkydownPremiumStatePanel(title = stringResource(R.string.media_catalog_empty),
                        body = "Aktuell werden keine veröffentlichten YouTube-Videos für diesen Artist angezeigt. Entfernte Verknüpfungen werden nicht durch andere Artists ersetzt.",
                        actionLabel = if (hasActiveFilters) stringResource(R.string.media_catalog_reset) else null,
                        onAction = if (hasActiveFilters) resetFilters else null)
                } else {
                    Text(text = stringResource(R.string.artist_catalog_result_summary, results.sumOf { it.size }, results.size),
                        style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    results.take(limit).forEach { group ->
                        key(catalogContextID, group.first().catalogSongId.ifBlank { "video:${group.first().id}" }) {
                            MusicCatalogSongRow(group, onOpenVideo)
                        }
                    }
                    if (results.isEmpty()) {
                        SkydownPremiumStatePanel(title = stringResource(R.string.media_catalog_no_results),
                            body = "Es gibt verknüpfte Videos, aber keine passen zu deiner Auswahl.",
                            actionLabel = stringResource(R.string.media_catalog_reset),
                            onAction = resetFilters)
                    }
                    if (results.size > limit) TextButton(onClick = { limit += 6 }, modifier = Modifier.heightIn(min = 48.dp)) {
                        Text(stringResource(R.string.media_catalog_more))
                    }
                }
            }
        }
    }
}
