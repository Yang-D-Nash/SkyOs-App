package com.nash.skyos.ui.component

import androidx.compose.animation.animateContentSize
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.PlayCircle
import androidx.compose.material.icons.filled.VideoLibrary
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import coil3.compose.AsyncImage
import com.nash.skyos.R
import com.nash.skyos.data.resolveYouTubeThumbnailUrl
import com.nash.skyos.ui.model.VideoHubItem

/** Presentation only: no new listener, player or matching policy. */
@Composable
fun MusicRelatedVideoPicker(videos: List<VideoHubItem>, onSelect: (VideoHubItem) -> Unit) {
    val ids = videos.map { it.id }
    var expanded by remember(ids) { mutableStateOf(false) }
    var limit by remember(ids) { mutableIntStateOf(3) }
    val state = stringResource(if (expanded) R.string.music_related_expanded else R.string.music_related_collapsed)
    Column(Modifier.fillMaxWidth().animateContentSize(skydownContentSizeRevealSpec()),
        verticalArrangement = Arrangement.spacedBy(8.dp)) {
        if (videos.size > 1) TextButton(onClick = { expanded = !expanded; if (!expanded) limit = 3 },
            modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp).semantics { stateDescription = state }) {
            Icon(Icons.Default.VideoLibrary, contentDescription = null)
            Spacer(Modifier.width(8.dp))
            Text(pluralStringResource(R.plurals.media_catalog_related, videos.size, videos.size), Modifier.weight(1f))
            Icon(if (expanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore, contentDescription = null)
        }
        if (videos.size == 1 || expanded) {
            videos.take(limit).forEach { video ->
                TextButton(onClick = { onSelect(video) }, modifier = Modifier.fillMaxWidth().heightIn(min = 56.dp)) {
                    Box(Modifier.size(56.dp), contentAlignment = Alignment.Center) {
                        Icon(Icons.Default.PlayCircle, contentDescription = null)
                        AsyncImage(model = resolveYouTubeThumbnailUrl(video.openUrl), contentDescription = null,
                            contentScale = ContentScale.Crop, modifier = Modifier.fillMaxSize())
                    }
                    Spacer(Modifier.width(12.dp))
                    Text(video.title, Modifier.weight(1f), color = MaterialTheme.colorScheme.onSurface)
                    Spacer(Modifier.width(8.dp))
                    Icon(Icons.Default.PlayCircle, contentDescription = null)
                }
            }
            if (videos.size > limit) TextButton(onClick = { limit = (limit + 3).coerceAtMost(videos.size) },
                modifier = Modifier.heightIn(min = 48.dp)) { Text(stringResource(R.string.music_related_more)) }
        }
    }
}
