package com.nash.skyos.ui.component

import androidx.compose.animation.animateContentSize
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.model.AiRequestNoticePresentation

/** Compact chat-adjacent chrome. Only redundant working details may be collapsed. */
@Composable
internal fun AiRequestStatusNotice(title: String, message: String, loading: Boolean,
    needsApproval: Boolean, tone: SkydownFeedbackTone) {
    val colors = MaterialTheme.colorScheme
    val accent = tone.accent(colors, colors.primary)
    val presentation = AiRequestNoticePresentation.resolve(loading, tone == SkydownFeedbackTone.Warning,
        tone == SkydownFeedbackTone.Error, needsApproval)
    var expanded by remember(title) { mutableStateOf(false) }
    val stateLabel = stringResource(if (presentation.allowsDetailsCollapse) R.string.feedback_state_loading else tone.descriptionResource)
    val header: @Composable () -> Unit = {
        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Box(Modifier.size(width = SkydownLottieTokens.signalWidth.dp,
                height = SkydownLottieTokens.signalHeight.dp).clearAndSetSemantics {}, contentAlignment = Alignment.Center) {
                val cue = when (presentation.activity) {
                    AiRequestNoticePresentation.Activity.Pending -> SkydownLottieCue.Pending
                    AiRequestNoticePresentation.Activity.Guidance -> SkydownLottieCue.Guidance
                    AiRequestNoticePresentation.Activity.Attention -> SkydownLottieCue.Attention
                    AiRequestNoticePresentation.Activity.StaticMark -> null
                }
                if (cue != null) SkydownLottieAccent(cue, accent, Modifier.matchParentSize())
                else Icon(tone.symbol, contentDescription = null, tint = accent, modifier = Modifier.size(20.dp))
            }
            Text(title, style = MaterialTheme.typography.titleSmall, color = colors.onSurface,
                modifier = Modifier.weight(1f).semantics { heading() })
            if (presentation.allowsDetailsCollapse) SkydownAnimatedIcon(if (expanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore,
                contentDescription = null, tint = accent, modifier = Modifier.size(20.dp))
        }
    }
    Surface(Modifier.fillMaxWidth().semantics { stateDescription = stateLabel; liveRegion = LiveRegionMode.Polite },
        shape = RoundedCornerShape(SkydownUiTokens.compactRadius), color = accent.copy(alpha = 0.06f),
        border = BorderStroke(1.dp, accent.copy(alpha = if (tone == SkydownFeedbackTone.Neutral) 0.12f else 0.4f))) {
        Column(Modifier.padding(12.dp).animateContentSize(skydownContentSizeRevealSpec(SkydownMotionTokens.statusEnterDurationMillis)),
            verticalArrangement = Arrangement.spacedBy(6.dp)) {
            if (presentation.allowsDetailsCollapse) {
                TextButton(onClick = { expanded = !expanded }, contentPadding = PaddingValues(0.dp),
                    modifier = Modifier.fillMaxWidth().heightIn(min = SkydownActionTokens.minimumTarget).semantics {
                        contentDescription = "$title, Arbeitsdetails"; stateDescription = if (expanded) "Ausgeklappt" else "Eingeklappt"
                    }) { header() }
                Text(stringResource(R.string.ai_request_status_notice_please_don_t_send), style = MaterialTheme.typography.bodySmall, color = colors.onSurfaceVariant)
            } else header()
            if (!presentation.allowsDetailsCollapse || expanded) SelectionContainer {
                Text(message, style = if (presentation.allowsDetailsCollapse) MaterialTheme.typography.bodySmall else MaterialTheme.typography.bodyLarge,
                    color = if (tone == SkydownFeedbackTone.Error || tone == SkydownFeedbackTone.Warning) colors.onSurface else colors.onSurfaceVariant)
            }
        }
    }
}
