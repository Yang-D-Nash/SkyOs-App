package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.Pause
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.model.MusicPreviewActivityPresentation

/** Fixed decorative status slot; transport state and all actions remain feature-owned. */
@Composable
internal fun MusicPreviewActivityIndicator(activity: MusicPreviewActivityPresentation, modifier: Modifier = Modifier) {
    Box(modifier.size(width = SkydownLottieTokens.signalWidth.dp,
        height = SkydownLottieTokens.signalHeight.dp).clearAndSetSemantics {}, contentAlignment = Alignment.Center) {
        val cue = when (activity) {
            MusicPreviewActivityPresentation.Failed -> SkydownLottieCue.Attention
            MusicPreviewActivityPresentation.Signal -> SkydownLottieCue.Signal
            MusicPreviewActivityPresentation.Pending -> SkydownLottieCue.Pending
            MusicPreviewActivityPresentation.Paused, MusicPreviewActivityPresentation.Idle -> null
        }
        if (cue != null) {
            // Replace this single player directly; do not overlap outgoing/incoming loops.
            SkydownLottieAccent(cue, if (activity == MusicPreviewActivityPresentation.Failed) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.primary,
                Modifier.fillMaxSize())
        } else if (activity == MusicPreviewActivityPresentation.Paused) {
            Icon(Icons.Default.Pause, contentDescription = null,
                tint = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.size(14.dp))
        }
    }
}

internal fun musicPreviewActionIcon(hasPreview: Boolean, hasOriginal: Boolean, activity: MusicPreviewActivityPresentation) =
    if (!hasPreview) { if (hasOriginal) Icons.AutoMirrored.Filled.OpenInNew else Icons.Default.MusicNote }
    else when (activity) {
        MusicPreviewActivityPresentation.Failed -> Icons.Default.Refresh
        MusicPreviewActivityPresentation.Signal, MusicPreviewActivityPresentation.Pending -> Icons.Default.Pause
        MusicPreviewActivityPresentation.Paused, MusicPreviewActivityPresentation.Idle -> Icons.Default.PlayArrow
    }
