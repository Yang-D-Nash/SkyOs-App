package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.animation.Crossfade
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.model.AiReplyActivityPresentation

/** One stable player; only the status label transitions, never the generated tokens. */
@Composable
internal fun AiReplyActivityIndicator(activity: AiReplyActivityPresentation, waitingText: String, accent: Color) {
    if (activity == AiReplyActivityPresentation.Hidden) return
    val title = when (activity) {
        AiReplyActivityPresentation.Waiting -> waitingText
        AiReplyActivityPresentation.Partial -> stringResource(R.string.ai_reply_partial)
        AiReplyActivityPresentation.Recorded -> stringResource(R.string.ai_reply_recorded)
        AiReplyActivityPresentation.Hidden -> ""
    }
    Row(Modifier.padding(top = SkydownUiTokens.stackSpacingMicro),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill), verticalAlignment = Alignment.Top) {
        SkydownLottieAccent(SkydownLottieCue.Pending, accent,
            Modifier.size(SkydownLottieTokens.signalWidth.dp, SkydownLottieTokens.signalHeight.dp), active = activity.animates)
        Crossfade(title, animationSpec = skydownCrossfadeSpec(), label = "ai.reply.activity") { label ->
            Text(label, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
