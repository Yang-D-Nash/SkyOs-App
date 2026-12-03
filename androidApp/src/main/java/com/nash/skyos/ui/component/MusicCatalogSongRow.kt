package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.resolveYouTubeThumbnailUrl
import com.nash.skyos.ui.model.VideoHubItem

/** One work, one primary action; alternate clips never block playback. */
@Composable
internal fun MusicCatalogSongRow(videos: List<VideoHubItem>,
    selection: com.nash.skyos.ui.model.ArtistVideoSelection = com.nash.skyos.ui.model.ArtistVideoSelection(),
    onSelect: (VideoHubItem) -> Unit) {
    val primary = videos.firstOrNull() ?: return
    val scheme = MaterialTheme.colorScheme
    val format = when (primary.catalogFormat.trim()) {
        "shorts" -> "YouTube · Shorts"
        "streams" -> "YouTube · ${stringResource(R.string.artist_catalog_live)}"
        else -> "YouTube · Video"
    }
    // Keine Kästen (Owner 03.12. „keine Kanten“): ruhige Liste mit feiner Trennlinie statt Karte je Werk.
    Column(Modifier.fillMaxWidth().drawBehind {
        drawLine(scheme.onSurface.copy(alpha = 0.10f), androidx.compose.ui.geometry.Offset(0f, size.height - 0.5f),
            androidx.compose.ui.geometry.Offset(size.width, size.height - 0.5f), strokeWidth = 1.dp.toPx())
    }.padding(vertical = 14.dp)) {
        Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            MusicVideoClipRow(title = primary.catalogSongTitle.ifBlank { primary.title }, metadata = format,
                artworkUrl = resolveYouTubeThumbnailUrl(primary.openUrl), identifier = "music.catalog.play.${primary.id}",
                isSelected = selection.matches(primary.id, primary.openUrl),
                onSelect = { onSelect(primary) })
            if (videos.size > 1) MusicRelatedVideoPicker(videos.drop(1),
                alwaysDisclose = true, disclosureTitle = stringResource(R.string.music_catalog_versions),
                selection = selection, onSelect = onSelect)
        }
    }
}
