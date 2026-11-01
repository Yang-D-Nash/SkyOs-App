package com.nash.skyos.ui.component

import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.colorspace.ColorSpaces
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.ui.theme.skydownSecondaryBackground

internal object AIWorkspaceModeTokens {
    const val minimumHeight = 64f
    const val radius = 16f
    const val iconSize = 18f
    const val gap = 8f
    const val headerInset = 8f
    const val inset = 12f
    const val titleSize = 14.2f
    const val subtitleSize = 12.2f
}

/** No execution or entitlement ownership. Reselect remains available to the optional tour. */
@Composable
internal fun AiWorkspaceModeButton(title: String, subtitle: String, icon: ImageVector,
    selected: Boolean, accent: Color, modifier: Modifier = Modifier, compact: Boolean = false, onSelect: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    val interaction = remember(title) { MutableInteractionSource() }
    val surface = accent.compositeOver(scheme.skydownSecondaryBackground().copy(alpha = 1f)).convert(ColorSpaces.Srgb)
    val ink = if (SkydownActionTokens.labelUsesWhite(surface.red, surface.green, surface.blue)) Color.White else Color.Black
    val shape = RoundedCornerShape(AIWorkspaceModeTokens.radius.dp)
    Row(modifier.fillMaxWidth().heightIn(min = if (compact) 44.dp else AIWorkspaceModeTokens.minimumHeight.dp)
        .skydownPressable(interaction).clip(shape)
        .background(if (selected) surface else scheme.skydownSecondaryBackground())
        .border(if (selected) 2.dp else 1.dp, accent.copy(alpha = if (selected) 1f else 0.18f), shape)
        .semantics(mergeDescendants = true) { contentDescription = "$title. $subtitle" }
        .selectable(selected = selected, interactionSource = interaction, indication = LocalIndication.current,
            role = Role.Button, onClick = onSelect).padding(if (compact) 8.dp else AIWorkspaceModeTokens.inset.dp),
        verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(AIWorkspaceModeTokens.gap.dp)) {
        Icon(if (selected) Icons.Default.CheckCircle else icon, contentDescription = null,
            tint = if (selected) ink else scheme.onSurface, modifier = Modifier.size(AIWorkspaceModeTokens.iconSize.dp))
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text(title, style = MaterialTheme.typography.labelLarge.copy(fontSize = AIWorkspaceModeTokens.titleSize.sp,
                fontWeight = FontWeight.SemiBold), color = if (selected) ink else scheme.onSurface)
            if (!compact) Text(subtitle, style = MaterialTheme.typography.labelSmall.copy(fontSize = AIWorkspaceModeTokens.subtitleSize.sp,
                fontWeight = FontWeight.Medium), color = if (selected) ink else scheme.onSurfaceVariant)
        }
    }
}
