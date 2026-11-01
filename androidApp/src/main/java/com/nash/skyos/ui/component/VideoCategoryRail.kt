package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.size
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.animation.Crossfade
import androidx.compose.ui.graphics.Color
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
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
    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
        categories.forEach { id ->
            val title = when (id) {
                "" -> stringResource(R.string.media_catalog_all)
                "music" -> stringResource(R.string.media_category_music)
                "performance" -> stringResource(R.string.media_category_performance)
                "backstage" -> stringResource(R.string.media_category_backstage)
                "film" -> stringResource(R.string.media_category_film)
                else -> id
            }
            val count = if (id.isEmpty()) videos.size else videos.count { it.catalogCategory.trim() == id }
            FilterChip(selected = selection == id, onClick = { onSelect(id) },
                leadingIcon = { Crossfade(selection == id, animationSpec = skydownCrossfadeSpec(), label = "videoCategorySelection") { selected ->
                    Icon(Icons.Default.Check, contentDescription = null,
                        tint = if (selected) androidx.compose.material3.MaterialTheme.colorScheme.primary else Color.Transparent)
                } },
                label = { Text("$title · $count") }, modifier = Modifier.heightIn(min = 48.dp))
        }
    }
}
