package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowUpward
import androidx.compose.material.icons.filled.HourglassEmpty
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.FilledIconButton
import androidx.compose.material3.IconButtonDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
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
import com.nash.skyos.ui.theme.skydownCardBackground
import com.nash.skyos.ui.theme.skydownSecondaryBackground

internal object DirectChatComposerTokens {
    const val maxUnits = 2000
    const val countdownThreshold = 200
    const val visibleLines = 5
    const val actionSize = 48f
    const val activitySize = 22f
}

/** Presentation only: account-bound drafts and idempotent sends stay in the feature state. */
@Composable
fun DirectChatComposer(draft: String, busy: Boolean, sending: Boolean,
    onDraft: (String) -> Unit, onSend: () -> Unit) {
    val remaining = DirectChatComposerTokens.maxUnits - draft.length
    val canSend = !busy && !sending && draft.isNotBlank() && remaining >= 0
    val reduceMotion = rememberSkydownReduceMotion()
    val scheme = MaterialTheme.colorScheme
    val surface = scheme.primary.compositeOver(scheme.skydownSecondaryBackground().copy(alpha = 1f)).convert(ColorSpaces.Srgb)
    val ink = if (SkydownActionTokens.labelUsesWhite(surface.red, surface.green, surface.blue)) Color.White else Color.Black
    val sendingLabel = stringResource(R.string.chat_composer_sending)
    Surface(modifier = Modifier.fillMaxWidth().imePadding().padding(horizontal = 16.dp, vertical = 8.dp),
        color = MaterialTheme.colorScheme.skydownCardBackground(), tonalElevation = 0.dp,
        shape = RoundedCornerShape(SkydownUiTokens.sheetHeroRadius), border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant)) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Row(verticalAlignment = Alignment.Bottom, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                SkydownPremiumTextField(value = draft, onValueChange = onDraft,
                    modifier = Modifier.weight(1f), placeholderContent = { Text(stringResource(R.string.chat_composer_message)) },
                    singleLine = false, minLines = 1, maxLines = DirectChatComposerTokens.visibleLines, cornerRadius = SkydownUiTokens.sheetHeroRadius, isError = remaining < 0,
                    keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences))
                FilledIconButton(onClick = onSend, shape = CircleShape, modifier = Modifier.size(DirectChatComposerTokens.actionSize.dp),
                    enabled = canSend, colors = IconButtonDefaults.filledIconButtonColors(containerColor = surface, contentColor = ink,
                        disabledContainerColor = if (sending) surface else scheme.skydownSecondaryBackground(),
                        disabledContentColor = if (sending) ink else scheme.onSurfaceVariant)) {
                    if (sending && !reduceMotion) CircularProgressIndicator(Modifier.size(DirectChatComposerTokens.activitySize.dp)
                        .semantics { contentDescription = sendingLabel }, color = ink, strokeWidth = 2.dp)
                    else Icon(if (sending) Icons.Default.HourglassEmpty else Icons.Default.ArrowUpward,
                        if (sending) sendingLabel else stringResource(R.string.chat_composer_send))
                }
            }
            if (remaining < 0) Text(stringResource(R.string.chat_composer_too_long),
                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.error,
                modifier = Modifier.semantics { liveRegion = LiveRegionMode.Polite })
            else if (remaining <= DirectChatComposerTokens.countdownThreshold) Text("${draft.length} / ${DirectChatComposerTokens.maxUnits}", style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant)
            Text(stringResource(if (sending) R.string.chat_composer_sending_help
                else if (busy) R.string.chat_composer_busy_help else R.string.chat_composer_ready_help),
                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.heightIn(min = 28.dp).semantics { liveRegion = LiveRegionMode.Polite })
        }
    }
}
