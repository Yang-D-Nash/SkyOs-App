package com.nash.skyos.ui.component

import androidx.compose.material.icons.automirrored.filled.KeyboardArrowRight
import androidx.compose.runtime.remember
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.expandVertically
import androidx.compose.animation.shrinkVertically
import androidx.compose.animation.core.tween
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Row
import androidx.compose.ui.Alignment
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.semantics.Role

/** Caller owns expansion so hero destinations can reveal the corresponding section. */
@Composable
fun VideoDisclosureSection(title: String, expanded: Boolean, onToggle: () -> Unit,
    drawsTopHairline: Boolean = true, content: @Composable () -> Unit) {
    val reduceMotion = rememberSkydownReduceMotion()
    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
        // SKYDOWN Deep: disclosure headers read like a camera slate between hairlines, not a filled card.
        val hairline = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.14f)
        Row(Modifier.fillMaxWidth().heightIn(min = 52.dp)
            .drawBehind {
                // Folgezeilen einer Gruppe teilen die Linie der Zeile darüber – keine Doppellinie (iOS gleich).
                if (drawsTopHairline) drawLine(hairline, Offset(0f, 0f), Offset(size.width, 0f), 1.dp.toPx())
                drawLine(hairline, Offset(0f, size.height), Offset(size.width, size.height), 1.dp.toPx())
            }
            .clickable(role = Role.Button, onClick = onToggle)
            .semantics { stateDescription = if (expanded) "Ausgeklappt" else "Eingeklappt" },
            verticalAlignment = Alignment.CenterVertically) {
            Text(title.uppercase(), modifier = Modifier.weight(1f), style = com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle,
                letterSpacing = 2.4.sp, color = MaterialTheme.colorScheme.onSurface)
            SkydownAnimatedIcon(if (expanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore, contentDescription = null,
                tint = MaterialTheme.colorScheme.primary)
        }
        AnimatedVisibility(expanded,
            enter = expandVertically(animationSpec = tween(if (reduceMotion) 0 else 180)),
            exit = shrinkVertically(animationSpec = tween(if (reduceMotion) 0 else 180))) { Column { content() } }
    }
}

/** Gleicher Schiefertafel-Stil als Link (Versalien, Chevron) – z. B. „Filmproduktion entdecken“ (iOS gleich). */
@Composable
fun VideoSlateLinkRow(title: String, onClick: () -> Unit, drawsTopHairline: Boolean = true) {
    val hairline = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.14f)
    val locale = LocalConfiguration.current.locales[0]
    val interaction = remember { MutableInteractionSource() }
    Row(Modifier.fillMaxWidth().heightIn(min = 52.dp)
        .drawBehind {
            if (drawsTopHairline) drawLine(hairline, Offset(0f, 0f), Offset(size.width, 0f), 1.dp.toPx())
            drawLine(hairline, Offset(0f, size.height), Offset(size.width, size.height), 1.dp.toPx())
        }
        .skydownPressable(interactionSource = interaction, pressedScale = 0.99f)
        .clickable(interactionSource = interaction, indication = null, role = Role.Button, onClick = onClick),
        verticalAlignment = Alignment.CenterVertically) {
        Text(title.uppercase(locale), modifier = Modifier.weight(1f), style = com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle,
            letterSpacing = 2.4.sp, color = MaterialTheme.colorScheme.onSurface)
        Icon(Icons.AutoMirrored.Filled.KeyboardArrowRight, contentDescription = null, tint = MaterialTheme.colorScheme.primary)
    }
}
