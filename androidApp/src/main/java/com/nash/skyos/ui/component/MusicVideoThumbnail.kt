package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.PlayCircle
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

/** Film-format artwork, not an album cover. The row retains the only click target. */
@Composable
internal fun MusicVideoThumbnail(url: String?) {
    MusicArtworkThumbnail(url = url,
        modifier = Modifier.size(MusicVideoClipTokens.artworkWidth.dp, MusicVideoClipTokens.artworkHeight.dp),
        fallbackIcon = Icons.Default.PlayCircle)
}
