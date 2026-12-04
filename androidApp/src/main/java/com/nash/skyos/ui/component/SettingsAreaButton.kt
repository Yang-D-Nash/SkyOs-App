package com.nash.skyos.ui.component

import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.background
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp

/** Segment der Bereichswahl (Premium-Audit 04.12., wie iOS): Text statt Kachel, Auswahl als Akzent-Kapsel. */
internal object SettingsAreaTokens {
    const val minimumHeight = 44f
    const val inset = 12f
    const val gap = 4f
    const val radius = 22f
    const val selectedTint = 0.16f
}

@Composable
internal fun SettingsAreaButton(title: String, selected: Boolean, modifier: Modifier = Modifier, onSelect: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    val interaction = remember(title) { MutableInteractionSource() }
    Box(modifier.fillMaxWidth().heightIn(min = SettingsAreaTokens.minimumHeight.dp)
        .skydownPressable(interaction).clip(RoundedCornerShape(SettingsAreaTokens.radius.dp))
        .background(scheme.primary.copy(alpha = if (selected) SettingsAreaTokens.selectedTint else 0f))
        .selectable(selected = selected, interactionSource = interaction, indication = LocalIndication.current,
            role = Role.Tab, onClick = onSelect).padding(horizontal = SettingsAreaTokens.inset.dp),
        contentAlignment = Alignment.Center) {
        Text(title, style = MaterialTheme.typography.labelLarge,
            fontWeight = if (selected) FontWeight.SemiBold else FontWeight.Medium,
            color = if (selected) scheme.onSurface else scheme.onSurfaceVariant, maxLines = 1, overflow = TextOverflow.Ellipsis)
    }
}
