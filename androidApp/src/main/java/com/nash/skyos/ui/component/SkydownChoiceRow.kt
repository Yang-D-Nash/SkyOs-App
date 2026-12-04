package com.nash.skyos.ui.component

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.outlined.Circle
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.theme.skydownSecondaryText

/**
 * SKYDOWN Deep: Auswahl ohne Rahmen – die gewählte Zeile leuchtet weich auf, Druck federt (iOS: `SkydownChoiceCard`).
 * Nur Darstellung; Auswahl, Speicherung und Regeln gehören dem Aufrufer.
 */
@Composable
fun SkydownChoiceRow(title: String, selected: Boolean, onSelect: () -> Unit, modifier: Modifier = Modifier,
    subtitle: String? = null, enabled: Boolean = true) {
    val accent = MaterialTheme.colorScheme.primary
    val interaction = remember { MutableInteractionSource() }
    val glow by animateFloatAsState(if (selected) 0.16f else 0.05f, skydownTween(SkydownMotionTokens.microInteractionMillis), label = "choice-glow")
    Row(
        modifier.fillMaxWidth().heightIn(min = 48.dp).clip(RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .background(Brush.horizontalGradient(listOf(accent.copy(alpha = glow), accent.copy(alpha = glow * 0.35f))))
            .skydownPressable(interactionSource = interaction, pressedScale = 0.986f)
            .selectable(selected = selected, enabled = enabled, interactionSource = interaction, indication = null,
                role = Role.RadioButton, onClick = onSelect)
            .padding(horizontal = 16.dp, vertical = 14.dp),
        horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.CenterVertically,
    ) {
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(title, style = MaterialTheme.typography.titleSmall)
            if (subtitle != null) Text(subtitle, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.skydownSecondaryText())
        }
        SkydownAnimatedIcon(if (selected) Icons.Filled.CheckCircle else Icons.Outlined.Circle, null,
            tint = if (selected) accent else MaterialTheme.colorScheme.skydownSecondaryText())
    }
}
