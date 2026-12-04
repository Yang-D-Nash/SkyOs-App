package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Schedule
import androidx.compose.material.icons.filled.WarningAmber
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.PlayDisabled
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.model.YouTubePlayerLoadPresentation
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle

@Composable
internal fun YouTubePlayerLoadStatus(state: EmbeddedMediaLoadState, retryEnabled: Boolean, onReload: () -> Unit) {
    val presentation = YouTubePlayerLoadPresentation.resolve(
        loading = state == EmbeddedMediaLoadState.Loading || state == EmbeddedMediaLoadState.Slow,
        slow = state == EmbeddedMediaLoadState.Slow, failed = state == EmbeddedMediaLoadState.Failed)
    val status = when (presentation) {
        YouTubePlayerLoadPresentation.Loading -> R.string.media_embed_loading
        YouTubePlayerLoadPresentation.Failed -> R.string.media_embed_failed
        YouTubePlayerLoadPresentation.Slow -> R.string.media_embed_slow
        YouTubePlayerLoadPresentation.Ready -> return
    }
    Column(Modifier.fillMaxWidth().testTag("video.player.load_status"),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact), verticalAlignment = Alignment.Top,
            modifier = Modifier.semantics(mergeDescendants = true) { liveRegion = LiveRegionMode.Polite }) {
            if (presentation == YouTubePlayerLoadPresentation.Loading) {
                SkydownLottieAccent(SkydownLottieCue.Pending, MaterialTheme.colorScheme.onSurfaceVariant,
                    Modifier.size(SkydownLottieTokens.signalWidth.dp, SkydownLottieTokens.signalHeight.dp))
            } else {
                SkydownAnimatedIcon(if (presentation == YouTubePlayerLoadPresentation.Failed) Icons.Default.WarningAmber else Icons.Default.Schedule,
                    contentDescription = null, modifier = Modifier.size(SkydownLottieTokens.signalWidth.dp, SkydownLottieTokens.signalHeight.dp),
                    tint = if (presentation == YouTubePlayerLoadPresentation.Failed) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.onSurfaceVariant)
            }
            Text(stringResource(status), style = SkydownBodyCaptionTextStyle, color = if (presentation == YouTubePlayerLoadPresentation.Failed)
                MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.onSurfaceVariant)
        }
        if (presentation.showsRecovery) {
            Text(stringResource(R.string.media_embed_restrictions), style = SkydownBodyCaptionTextStyle,
                color = MaterialTheme.colorScheme.onSurfaceVariant)
            TextButton(onClick = onReload, enabled = retryEnabled,
                modifier = Modifier.fillMaxWidth().heightIn(min = SkydownActionTokens.minimumTarget).testTag("video.player.reload")) {
                Icon(Icons.Default.Refresh, contentDescription = null, modifier = Modifier.padding(end = SkydownUiTokens.stackSpacingCompact))
                Text(stringResource(R.string.media_embed_reload))
            }
        }
    }
}

@Composable
internal fun YouTubePlayerInvalidSource() {
    Column(Modifier.fillMaxWidth().heightIn(min = 220.dp).testTag("video.player.invalid_source").semantics(mergeDescendants = true) {},
        horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(
            SkydownUiTokens.stackSpacingCompact, Alignment.CenterVertically)) {
        Icon(Icons.Default.PlayDisabled, contentDescription = null, modifier = Modifier.size(32.dp), tint = MaterialTheme.colorScheme.onSurface)
        Text(stringResource(R.string.video_player_invalid_title), style = MaterialTheme.typography.titleMedium,
            color = MaterialTheme.colorScheme.onSurface, textAlign = TextAlign.Center)
        Text(stringResource(R.string.video_player_invalid_body), style = SkydownBodyCaptionTextStyle,
            color = MaterialTheme.colorScheme.onSurfaceVariant, textAlign = TextAlign.Center)
    }
}
