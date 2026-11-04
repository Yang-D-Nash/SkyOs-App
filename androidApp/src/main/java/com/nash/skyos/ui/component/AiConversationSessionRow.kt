package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.AiConversationHistorySessionSnapshot

@Composable
internal fun AiConversationSessionRow(session: AiConversationHistorySessionSnapshot, isSelected: Boolean,
    accent: Color, enabled: Boolean, onSelect: () -> Unit) {
    val colors = MaterialTheme.colorScheme
    val largeText = LocalDensity.current.fontScale >= 1.5f
    val shape = RoundedCornerShape(SkydownUiTokens.elevatedPanelRadius)
    val interaction = remember(session.sessionId) { MutableInteractionSource() }
    val countLabel = when (session.promptCount) {
        0 -> stringResource(R.string.ai_session_count_new)
        1 -> stringResource(R.string.ai_session_count_one)
        else -> stringResource(R.string.ai_session_count_many, session.promptCount)
    }
    Column(Modifier.fillMaxWidth().background(if (isSelected) accent.copy(alpha = 0.10f) else colors.surface.copy(alpha = 0.74f), shape)
        .border(1.dp, accent.copy(alpha = if (isSelected) 0.24f else 0.10f), shape)
        .clip(shape).skydownPressable(interaction, pressedScale = SkydownActionTokens.pressedScale)
        .clickable(interactionSource = interaction, indication = LocalIndication.current,
            enabled = enabled, role = Role.Button, onClick = onSelect).semantics { selected = isSelected }
        .padding(14.dp), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense)) {
        Row {
            Text(session.title, style = MaterialTheme.typography.labelLarge, fontWeight = FontWeight.Bold,
                maxLines = if (largeText) Int.MAX_VALUE else 2, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f))
            if (isSelected) Icon(Icons.Default.CheckCircle, contentDescription = null, tint = accent)
        }
        Text(session.preview.ifBlank { stringResource(R.string.ai_session_preview_empty) },
            style = MaterialTheme.typography.bodySmall, color = colors.onSurfaceVariant,
            maxLines = if (largeText) Int.MAX_VALUE else 2, overflow = TextOverflow.Ellipsis)
        Text(countLabel, style = MaterialTheme.typography.labelSmall, color = if (isSelected) accent else colors.onSurfaceVariant)
    }
}
