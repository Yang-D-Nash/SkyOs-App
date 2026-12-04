package com.nash.skyos.ui.component

import androidx.compose.animation.animateContentSize
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.size
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.VideoLibrary
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.resolveYouTubeThumbnailUrl
import com.nash.skyos.ui.model.VideoHubItem

/** Presentation only: no new listener, player or matching policy. */
@Composable
fun MusicRelatedVideoPicker(videos: List<VideoHubItem>, onSelect: (VideoHubItem) -> Unit) =
    MusicRelatedVideoPicker(videos, false, null, onSelect = onSelect)

@Composable
fun MusicRelatedVideoPicker(
    videos: List<VideoHubItem>,
    alwaysDisclose: Boolean = false,
    disclosureTitle: String? = null,
    selection: com.nash.skyos.ui.model.ArtistVideoSelection = com.nash.skyos.ui.model.ArtistVideoSelection(),
    onSelect: (VideoHubItem) -> Unit,
) {
    val ids = videos.map { it.id }
    val disclosureInteraction = remember { MutableInteractionSource() }
    var window by rememberMusicRelatedVideoWindow()
    val expanded = window.expanded
    val selectedIndex = videos.indexOfFirst { selection.matches(it.id, it.openUrl) }.takeIf { it >= 0 }
    var previousIds by rememberSaveable { mutableStateOf(ids) }
    LaunchedEffect(ids) {
        window = window.reconcile(previousIds, ids)
        previousIds = ids
    }
    LaunchedEffect(Unit) { window = window.enter(videos.size, selectedIndex) }
    val hasSelection = videos.any { selection.matches(it.id, it.openUrl) }
    val state = stringResource(if (expanded) R.string.music_related_expanded else R.string.music_related_collapsed) +
        if (hasSelection) ", " + stringResource(R.string.video_selection_selected) else ""
    Column(Modifier.fillMaxWidth().animateContentSize(skydownContentSizeRevealSpec()),
        verticalArrangement = Arrangement.spacedBy(8.dp)) {
        if (videos.isNotEmpty() && (videos.size > 1 || alwaysDisclose)) TextButton(onClick = { window = window.toggle(videos.size, selectedIndex) },
            interactionSource = disclosureInteraction,
            contentPadding = PaddingValues(vertical = SkydownUiTokens.stackSpacingNano),
            modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)
                .skydownPressable(disclosureInteraction, pressedScale = 0.982f).semantics { stateDescription = state }) {
            Icon(Icons.Default.VideoLibrary, contentDescription = null, tint = MaterialTheme.colorScheme.onSurfaceVariant)
            Spacer(Modifier.width(8.dp))
            Text(disclosureTitle?.let { "$it (${videos.size})" }
                ?: pluralStringResource(R.plurals.media_catalog_related, videos.size, videos.size), Modifier.weight(1f),
                color = MaterialTheme.colorScheme.onSurfaceVariant)
            if (hasSelection) Icon(Icons.Default.CheckCircle, contentDescription = null,
                modifier = Modifier.size(18.dp), tint = MaterialTheme.colorScheme.primary)
            SkydownAnimatedIcon(if (expanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore, contentDescription = null,
                tint = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        if ((!alwaysDisclose && videos.size == 1) || expanded) {
            videos.slice(window.visibleRange(videos.size)).forEach { video -> key(video.id) {
                MusicVideoClipRow(title = video.title, metadata = video.notes.ifEmpty { video.projectName },
                    artworkUrl = resolveYouTubeThumbnailUrl(video.openUrl), identifier = "music.catalog.variant.${video.id}",
                    isSelected = selection.matches(video.id, video.openUrl),
                    onSelect = { onSelect(video) })
            } }
            if (window.pageCount(videos.size) > 1) MusicRelatedVideoNavigation(videos.size, selectedIndex, window) { window = it }
        }
    }
}
