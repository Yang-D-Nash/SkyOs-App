package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowDownward
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp

/**
 * Schwebende Pille über Inhalten (z. B. „Neueste Nachrichten“) – Android-Gegenstück zur iOS-Liquid-Glass-Pille:
 * dichte Fläche mit weichem Schatten statt Glas, Druckfeder + Haptik, keine Kontur.
 */
@Composable
fun SkydownFloatingPill(text: String, modifier: Modifier = Modifier, icon: ImageVector = Icons.Default.ArrowDownward, onClick: () -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    val scheme = MaterialTheme.colorScheme
    Row(
        modifier.heightIn(min = 44.dp).shadow(12.dp, CircleShape, ambientColor = scheme.scrim, spotColor = scheme.scrim)
            .clip(CircleShape).background(scheme.surfaceContainerHigh.copy(alpha = 0.96f))
            .skydownPressable(interactionSource = interaction, pressedScale = 0.95f)
            .clickable(interactionSource = interaction, indication = null, role = Role.Button, onClick = onClick)
            .padding(horizontal = 16.dp, vertical = 10.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(icon, contentDescription = null, modifier = Modifier.size(18.dp), tint = scheme.primary)
        Text(text, style = MaterialTheme.typography.labelLarge, color = scheme.onSurface, maxLines = 1)
    }
}
