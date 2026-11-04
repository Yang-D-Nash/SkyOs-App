package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.model.VideoHubItem

/** Loaded-catalog counts, not a remote total or intersected search count. */
@Composable
fun VideoCategoryRail(videos: List<VideoHubItem>, selection: String, onSelect: (String) -> Unit) {
    val available = (videos.map { it.catalogCategory.trim() }.filter { it.isNotBlank() } +
        listOf(selection).filter { it.isNotBlank() }).distinct()
    val known = listOf("music", "performance", "backstage", "film")
    val categories = listOf("") + known.filter { it in available } + available.filter { it !in known }.sorted()
    BoxWithConstraints(Modifier.fillMaxWidth()) {
        val columns = if (!constraints.hasBoundedWidth || LocalDensity.current.fontScale >= 1.3f) 1 else
            ((maxWidth.value + VideoCategoryChoiceTokens.spacing) /
                (VideoCategoryChoiceTokens.columnMinimum + VideoCategoryChoiceTokens.spacing)).toInt().coerceIn(1, categories.size)
        Column(verticalArrangement = Arrangement.spacedBy(VideoCategoryChoiceTokens.spacing.dp)) {
            categories.chunked(columns).forEach { group ->
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(VideoCategoryChoiceTokens.spacing.dp)) {
                    group.forEach { id ->
                        val title = when (id) {
                            "" -> stringResource(R.string.media_catalog_all)
                            "music" -> stringResource(R.string.media_category_music)
                            "performance" -> stringResource(R.string.media_category_performance)
                            "backstage" -> stringResource(R.string.media_category_backstage)
                            "film" -> stringResource(R.string.media_category_film)
                            else -> id
                        }
                        val count = if (id.isEmpty()) videos.size else videos.count { it.catalogCategory.trim() == id }
                        VideoCategoryChoice(title, count, selection == id, { onSelect(id) }, Modifier.weight(1f))
                    }
                    repeat(columns - group.size) { Spacer(Modifier.weight(1f)) }
                }
            }
        }
    }
}
