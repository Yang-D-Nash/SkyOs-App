package com.nash.skyos.ui.help

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.AccountTree
import androidx.compose.material.icons.filled.CalendarMonth
import androidx.compose.material.icons.filled.ChatBubbleOutline
import androidx.compose.material.icons.filled.NotificationsNone
import androidx.compose.material.icons.filled.ShoppingBag
import androidx.compose.material.icons.filled.Inventory2
import androidx.compose.material.icons.filled.Public
import androidx.compose.material.icons.automirrored.filled.MenuBook
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.height
import androidx.compose.material.icons.filled.Bolt
import androidx.compose.runtime.getValue
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.CompositingStrategy
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.semantics.ProgressBarRangeInfo
import androidx.compose.ui.semantics.progressBarRangeInfo
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Bundled vector cues only; no network media or execution. */
internal fun quickStartReadingPage(proposed: Int, count: Int): Int =
    if (count > 0) proposed.coerceIn(0, count - 1) else 0

@Composable
fun TourTopicIcon(topic: String) {
    val icon = when (topic) {
        "music" -> Icons.Default.MusicNote
        "ai_start", "ai_practice" -> Icons.Default.AutoAwesome
        "agent_practice" -> Icons.Default.Person
        "workflow_practice" -> Icons.Default.AccountTree
        "planning" -> Icons.Default.CalendarMonth
        "chat" -> Icons.Default.ChatBubbleOutline
        "push" -> Icons.Default.NotificationsNone
        "shop" -> Icons.Default.ShoppingBag
        "tracking" -> Icons.Default.Inventory2
        else -> Icons.Default.Public
    }
    Surface(shape = RoundedCornerShape(12.dp), color = MaterialTheme.colorScheme.primaryContainer) {
        Icon(icon, contentDescription = null, modifier = Modifier.padding(10.dp).size(24.dp), tint = MaterialTheme.colorScheme.onPrimaryContainer)
    }
}

/** SKYDOWN Deep: kantenlos – Zeilen liegen auf der Welt, keine Fläche (iOS gleich). */
@Composable
fun TourPracticePreview() {
    val stages = listOf(
        Icons.Default.ChatBubbleOutline to "Fragen · der Chip zeigt den erkannten Weg",
        Icons.Default.AutoAwesome to "Bilder · „Mach ein Bild von …“",
        Icons.Default.Bolt to "Aufgaben · Erinnerungen über den Agent",
    )
    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
        stages.forEach { (icon, text) ->
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.CenterVertically) {
                Icon(icon, contentDescription = null, modifier = Modifier.size(22.dp), tint = MaterialTheme.colorScheme.primary)
                Text(text, style = MaterialTheme.typography.bodyMedium, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
        }
    }
}

@Composable
fun TourReadingMode() {
    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp), verticalAlignment = Alignment.CenterVertically) {
        Icon(Icons.AutoMirrored.Filled.MenuBook, contentDescription = null, modifier = Modifier.size(20.dp),
            tint = MaterialTheme.colorScheme.onSurfaceVariant)
        Text(stringResource(R.string.tour_visuals_read_up_no_execution), style = MaterialTheme.typography.titleSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}

/** Lichtstrich statt System-Fortschritt: läuft an beiden Enden weich aus, der gefüllte Teil federt mit (iOS `TourProgressLine`). */
@Composable
fun TourProgressLine(value: Float, modifier: Modifier = Modifier) {
    val accent = MaterialTheme.colorScheme.primary
    val muted = MaterialTheme.colorScheme.onSurfaceVariant
    val reduceMotion = rememberSkydownReduceMotion()
    val progress by animateFloatAsState(value.coerceIn(0f, 1f),
        if (reduceMotion) snap() else spring(dampingRatio = 0.86f, stiffness = Spring.StiffnessMediumLow), label = "tourProgress")
    Box(
        modifier.fillMaxWidth().height(3.dp).graphicsLayer { compositingStrategy = CompositingStrategy.Offscreen }
            .drawWithContent {
                drawContent()
                drawRect(Brush.horizontalGradient(0f to Color.Transparent, 0.04f to Color.Black, 0.96f to Color.Black, 1f to Color.Transparent),
                    blendMode = BlendMode.DstIn)
            }
            .semantics { progressBarRangeInfo = ProgressBarRangeInfo(progress, 0f..1f) },
    ) {
        Box(Modifier.matchParentSize().clip(RoundedCornerShape(50)).background(muted.copy(alpha = 0.14f)))
        Box(Modifier.fillMaxWidth(progress).fillMaxHeight().clip(RoundedCornerShape(50))
            .background(Brush.horizontalGradient(listOf(accent.copy(alpha = 0.35f), accent))))
    }
}
