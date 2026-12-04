package com.nash.skyos.ui.component

import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle

/**
 * Schiefertafel-Zeile wie iOS SkydownDisclosureSection/HomeChatEntry: nur eine Linie oben (gestapelte Zeilen teilen sie),
 * feste Symbolbreite, Versalien-Titel, Zusammenfassung, Akzent-Chevron. Kein Kasten (Audit 04.12.).
 */
@Composable
fun SkydownSlateRow(
    icon: ImageVector, title: String, summary: String?, trailing: ImageVector?,
    onClick: (() -> Unit)?, modifier: Modifier = Modifier,
) {
    val hairline = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.14f)
    val haptics = LocalHapticFeedback.current
    val interaction = remember { MutableInteractionSource() }
    val tap = if (onClick == null) Modifier else Modifier
        .skydownPressable(interactionSource = interaction, pressedScale = 0.99f)
        .clickable(interactionSource = interaction, indication = null, role = Role.Button) {
            haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove); onClick()
        }
    Row(modifier.fillMaxWidth().heightIn(min = 52.dp)
        .drawBehind { drawLine(hairline, Offset(0f, 0f), Offset(size.width, 0f), 1.dp.toPx()) }
        .then(tap).padding(vertical = 14.dp),
        verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        Icon(icon, null, tint = MaterialTheme.colorScheme.primary, modifier = Modifier.width(24.dp))
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(title.uppercase(), style = SkydownHeroEyebrowTextStyle, letterSpacing = 2.4.sp,
                color = MaterialTheme.colorScheme.onSurface, maxLines = 1)
            if (!summary.isNullOrBlank()) Text(summary, style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        if (trailing != null) Icon(trailing, null, tint = MaterialTheme.colorScheme.primary)
    }
}
