package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.size
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

@Composable
internal fun YouTubePlayerLoadStatus(state: EmbeddedMediaLoadState, retryEnabled: Boolean, onReload: () -> Unit) {
    val status = when (state) {
        EmbeddedMediaLoadState.Loading -> R.string.media_embed_loading
        EmbeddedMediaLoadState.Failed -> R.string.media_embed_failed
        EmbeddedMediaLoadState.Slow -> R.string.media_embed_slow
        EmbeddedMediaLoadState.Ready -> null
    }
    status?.let { message ->
        Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
            verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier.semantics(mergeDescendants = true) { liveRegion = LiveRegionMode.Polite }) {
            if (state == EmbeddedMediaLoadState.Loading || state == EmbeddedMediaLoadState.Slow) {
                CircularProgressIndicator(Modifier.size(16.dp).clearAndSetSemantics {},
                    color = MaterialTheme.colorScheme.onSurfaceVariant, strokeWidth = 2.dp)
            }
            Text(stringResource(message), color = if (state == EmbeddedMediaLoadState.Failed) MaterialTheme.colorScheme.error
                else MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
    if (state == EmbeddedMediaLoadState.Failed || state == EmbeddedMediaLoadState.Slow) {
        Text(stringResource(R.string.media_embed_restrictions), style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant)
        TextButton(onClick = onReload, enabled = retryEnabled,
            modifier = Modifier.heightIn(min = 48.dp).testTag("video.player.reload")) {
            Text(stringResource(R.string.media_embed_reload))
        }
    }
}
