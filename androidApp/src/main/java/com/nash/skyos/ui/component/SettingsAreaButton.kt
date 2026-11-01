package com.nash.skyos.ui.component

import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.theme.skydownCardBackground

internal object SettingsAreaTokens {
    const val minimumWidth = 145f
    const val minimumHeight = 56f
    const val iconSize = 20f
    const val checkSize = 18f
    const val inset = 12f
    const val gap = 8f
    const val radius = 16f
    const val selectedTint = 0.08f
}

@Composable
internal fun SettingsAreaButton(title: String, icon: ImageVector, selected: Boolean,
    modifier: Modifier = Modifier, onSelect: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    val interaction = remember(title) { MutableInteractionSource() }
    val shape = RoundedCornerShape(SettingsAreaTokens.radius.dp)
    Row(modifier.fillMaxWidth().heightIn(min = SettingsAreaTokens.minimumHeight.dp)
        .skydownPressable(interaction).clip(shape)
        .background(scheme.skydownCardBackground())
        .background(scheme.primary.copy(alpha = if (selected) SettingsAreaTokens.selectedTint else 0f))
        .border(if (selected) 2.dp else 1.dp, scheme.primary.copy(alpha = if (selected) 0.6f else 0.12f), shape)
        .selectable(selected = selected, interactionSource = interaction, indication = LocalIndication.current,
            role = Role.Button, onClick = onSelect).padding(SettingsAreaTokens.inset.dp),
        verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(SettingsAreaTokens.gap.dp)) {
        Icon(icon, contentDescription = null, modifier = Modifier.size(SettingsAreaTokens.iconSize.dp))
        Text(title, Modifier.weight(1f), style = MaterialTheme.typography.labelLarge, color = scheme.onSurface)
        if (selected) Icon(Icons.Default.Check, contentDescription = null, modifier = Modifier.size(SettingsAreaTokens.checkSize.dp))
    }
}
