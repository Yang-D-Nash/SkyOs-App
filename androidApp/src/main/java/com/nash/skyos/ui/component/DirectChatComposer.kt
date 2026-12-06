package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.foundation.border
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.collectIsFocusedAsState
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.semantics.Role
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowUpward
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.unit.dp
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.colorspace.ColorSpaces
import com.nash.skyos.R
import com.nash.skyos.ui.theme.skydownSecondaryBackground

internal object DirectChatComposerTokens {
    const val maxUnits = 2000
    const val countdownThreshold = 200
    const val visibleLines = 5
    const val actionSize = 36f
    const val hitSize = 44f
    const val activitySize = 18f
    const val capsuleRadius = 24f
}

/** Presentation only: account-bound drafts and idempotent sends stay in the feature state. */
@Composable
fun DirectChatComposer(draft: String, busy: Boolean, sending: Boolean,
    onDraft: (String) -> Unit, onSend: () -> Unit) {
    val remaining = DirectChatComposerTokens.maxUnits - draft.length
    val canSend = !busy && !sending && draft.isNotBlank() && remaining >= 0
    val scheme = MaterialTheme.colorScheme
    val surface = scheme.primary.compositeOver(scheme.skydownSecondaryBackground().copy(alpha = 1f)).convert(ColorSpaces.Srgb)
    val ink = if (SkydownActionTokens.labelUsesWhite(surface.red, surface.green, surface.blue)) Color.White else Color.Black
    val reduceMotion = rememberSkydownReduceMotion()
    val sendSurface by animateColorAsState(if (canSend || sending) surface else scheme.onSurfaceVariant.copy(alpha = 0.14f),
        animationSpec = if (reduceMotion) snap() else tween(SkydownMotionTokens.microInteractionMillis), label = "chatSendSurface")
    val sendInk by animateColorAsState(if (canSend || sending) ink else scheme.onSurfaceVariant.copy(alpha = 0.5f),
        animationSpec = if (reduceMotion) snap() else tween(SkydownMotionTokens.microInteractionMillis), label = "chatSendInk")
    val sendInteraction = remember { MutableInteractionSource() }
    val sendingLabel = stringResource(R.string.chat_composer_sending)
    val sendLabel = stringResource(R.string.chat_composer_send)
    val capsule = RoundedCornerShape(DirectChatComposerTokens.capsuleRadius.dp)
    val focus = remember { MutableInteractionSource() }
    val focused by focus.collectIsFocusedAsState()
    val rim by animateColorAsState(when {
        remaining < 0 -> scheme.error
        focused -> scheme.primary.copy(alpha = 0.45f)
        else -> scheme.primary.copy(alpha = 0.14f)
    }, animationSpec = if (reduceMotion) snap() else tween(SkydownMotionTokens.microInteractionMillis), label = "chatComposerRim")
    val dark = scheme.background.luminance() < 0.5f
    Column(Modifier.fillMaxWidth().imePadding().padding(start = 12.dp, end = 12.dp, top = 6.dp, bottom = 8.dp),
        verticalArrangement = Arrangement.spacedBy(6.dp)) {
        // Floating capsule over the timeline instead of a full-width bar.
        Row(Modifier.fillMaxWidth()
            .shadow(16.dp, capsule, clip = false, spotColor = Color.Black.copy(alpha = if (dark) 0.45f else 0.14f))
            .clip(capsule)
            .background(scheme.skydownSecondaryBackground().copy(alpha = if (dark) 0.92f else 0.96f))
            .border(if (remaining < 0) 1.5.dp else 0.75.dp, rim, capsule),
            verticalAlignment = Alignment.Bottom) {
            BasicTextField(value = draft, onValueChange = onDraft, interactionSource = focus,
                modifier = Modifier.weight(1f).padding(start = 18.dp, top = 13.dp, bottom = 13.dp, end = 4.dp),
                textStyle = MaterialTheme.typography.bodyLarge.copy(color = scheme.onSurface),
                cursorBrush = SolidColor(scheme.primary), minLines = 1, maxLines = DirectChatComposerTokens.visibleLines,
                keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
                decorationBox = { inner ->
                    Box {
                        if (draft.isEmpty()) Text(stringResource(R.string.chat_composer_message),
                            style = MaterialTheme.typography.bodyLarge, color = scheme.onSurfaceVariant, maxLines = 1)
                        inner()
                    }
                })
            Box(Modifier.padding(end = 2.dp, bottom = 2.dp).size(DirectChatComposerTokens.hitSize.dp)
                .skydownPressable(sendInteraction, enabled = canSend)
                .clickable(interactionSource = sendInteraction, indication = null, enabled = canSend, role = Role.Button, onClick = onSend)
                .semantics { contentDescription = if (sending) sendingLabel else sendLabel },
                contentAlignment = Alignment.Center) {
                Box(Modifier.size(DirectChatComposerTokens.actionSize.dp).scale(if (canSend || sending) 1f else 0.88f)
                    .background(sendSurface, CircleShape), contentAlignment = Alignment.Center) {
                    if (sending) SkydownLottieAccent(SkydownLottieCue.Pending, sendInk,
                        Modifier.size(DirectChatComposerTokens.activitySize.dp))
                    else Icon(Icons.Default.ArrowUpward, null, Modifier.size(DirectChatComposerTokens.activitySize.dp), tint = sendInk)
                }
            }
        }
        if (remaining < 0) Text(stringResource(R.string.chat_composer_too_long),
            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.error,
            modifier = Modifier.semantics { liveRegion = LiveRegionMode.Polite })
        else if (remaining <= DirectChatComposerTokens.countdownThreshold) Text("${draft.length} / ${DirectChatComposerTokens.maxUnits}", style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant)
        if (sending || busy) Text(stringResource(if (sending) R.string.chat_composer_sending_help else R.string.chat_composer_busy_help),
            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
            modifier = Modifier.semantics { liveRegion = LiveRegionMode.Polite })
    }
}
