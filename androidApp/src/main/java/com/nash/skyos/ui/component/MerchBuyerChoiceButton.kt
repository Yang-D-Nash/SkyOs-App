package com.nash.skyos.ui.component

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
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
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.unit.dp

internal object MerchBuyerChoiceTokens {
    const val minimumWidth = 96f
    /** Lange Farbnamen bekommen breitere Spalten statt Umbruch (wie iOS). */
    const val wideMinimumWidth = 160f
    const val wideOptionCharacters = 6
    const val minimumHeight = 48f
    const val radius = 12f
    const val gap = 8f
    const val inset = 10f
    const val iconSize = 16f
    const val selectedTint = 0.16f
    const val idleTint = 0.08f
    const val selectedBorder = 0.60f
    const val idleBorder = 0f // Ruhezustand ohne Rahmen; Auswahl zeigt die Kontur.
    const val duration = 0.16f
}

@Composable
internal fun MerchBuyerChoiceButton(title: String, option: String, selected: Boolean,
    modifier: Modifier = Modifier, onSelect: () -> Unit) {
    val colors = MaterialTheme.colorScheme
    val interaction = remember(title, option) { MutableInteractionSource() }
    val reduceMotion = rememberSkydownReduceMotion()
    val fill by animateColorAsState(colors.primary.copy(alpha = if (selected) MerchBuyerChoiceTokens.selectedTint else MerchBuyerChoiceTokens.idleTint),
        animationSpec = if (reduceMotion) snap() else tween((MerchBuyerChoiceTokens.duration * 1000).toInt()), label = "merchChoiceFill")
    val border by animateColorAsState(colors.primary.copy(alpha = if (selected) MerchBuyerChoiceTokens.selectedBorder else MerchBuyerChoiceTokens.idleBorder),
        animationSpec = if (reduceMotion) snap() else tween((MerchBuyerChoiceTokens.duration * 1000).toInt()), label = "merchChoiceBorder")
    val checkmark = animateFloatAsState(
        targetValue = if (selected) 1f else 0f,
        animationSpec = if (reduceMotion) snap() else tween((MerchBuyerChoiceTokens.duration * 1000).toInt()),
        label = "merchChoiceCheckmark",
    )
    val shape = RoundedCornerShape(MerchBuyerChoiceTokens.radius.dp)
    Row(modifier.fillMaxWidth().heightIn(min = MerchBuyerChoiceTokens.minimumHeight.dp)
        .skydownPressable(interaction).clip(shape).background(fill)
        .border(if (selected) 2.dp else 1.dp, border, shape)
        .selectable(selected = selected, interactionSource = interaction, indication = LocalIndication.current,
            role = Role.Button, onClick = { if (!selected) onSelect() })
        .semantics { contentDescription = "$title: $option" }
        .padding(horizontal = MerchBuyerChoiceTokens.inset.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(MerchBuyerChoiceTokens.gap.dp, Alignment.CenterHorizontally)) {
        Text(option, style = MaterialTheme.typography.labelLarge, color = colors.onSurface,
            maxLines = if (androidx.compose.ui.platform.LocalDensity.current.fontScale >= 1.5f) 3 else 1,
            overflow = androidx.compose.ui.text.style.TextOverflow.Ellipsis,
            modifier = Modifier.weight(1f, fill = false).clearAndSetSemantics {})
        Icon(Icons.Default.Check, contentDescription = null, tint = colors.onSurface,
            modifier = Modifier.size(MerchBuyerChoiceTokens.iconSize.dp).graphicsLayer {
                val visibility = checkmark.value
                val scale = if (reduceMotion) 1f else 0.72f + 0.28f * visibility
                alpha = visibility
                scaleX = scale
                scaleY = scale
            })
    }
}
