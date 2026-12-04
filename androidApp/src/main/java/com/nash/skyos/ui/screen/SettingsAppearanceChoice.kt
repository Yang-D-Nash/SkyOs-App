package com.nash.skyos.ui.screen

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.scale
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.skydownPressable

/**
 * Listenzeile wie in den Systemeinstellungen: eine Haarlinie, Häkchen am gewählten Eintrag, kein Kasten
 * (Premium-Audit 04.12.). iOS: AppearanceChoiceCard.
 */
@Composable
internal fun AppearanceChoiceRow(
    title: String,
    selected: Boolean,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val hairline = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.12f)
    val haptics = LocalHapticFeedback.current
    val interaction = remember { MutableInteractionSource() }
    val reduceMotion = rememberSkydownReduceMotion()
    val checkScale by animateFloatAsState(if (selected || reduceMotion) 1f else 0.6f, label = "appearanceCheck")
    Row(
        modifier
            .fillMaxWidth()
            .heightIn(min = 56.dp)
            .drawBehind { drawLine(hairline, Offset(0f, size.height), Offset(size.width, size.height), 1.dp.toPx()) }
            .skydownPressable(interactionSource = interaction, pressedScale = 0.99f)
            .clickable(interactionSource = interaction, indication = null, role = Role.RadioButton) {
                haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove); onClick()
            }
            .semantics { this.selected = selected },
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = title,
            modifier = Modifier.weight(1f),
            fontWeight = if (selected) FontWeight.SemiBold else FontWeight.Normal,
            color = MaterialTheme.colorScheme.onSurface,
            maxLines = 1,
        )
        if (selected) Icon(Icons.Default.Check, contentDescription = null, tint = MaterialTheme.colorScheme.primary,
            modifier = Modifier.scale(checkScale))
    }
}
