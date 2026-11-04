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
import androidx.compose.material.icons.filled.CenterFocusStrong
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.automirrored.filled.MenuBook
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material.icons.filled.CheckCircleOutline
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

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

@Composable
fun TourPracticePreview() {
    val stages = listOf(
        Icons.Default.CenterFocusStrong to "Orientieren · markierte Bereiche finden",
        Icons.Default.Edit to "Ausprobieren · eigene Beispiele eingeben",
        Icons.Default.CheckCircleOutline to "Abschließen · ohne etwas zu senden",
    )
    Surface(shape = RoundedCornerShape(16.dp), tonalElevation = 2.dp) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            stages.forEach { (icon, text) ->
                Row(horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.CenterVertically) {
                    Icon(icon, contentDescription = null, modifier = Modifier.size(24.dp))
                    Text(text, style = MaterialTheme.typography.bodyMedium)
                }
            }
        }
    }
}

@Composable
fun TourReadingMode() {
    Surface(shape = RoundedCornerShape(12.dp), tonalElevation = 2.dp) {
        Row(Modifier.fillMaxWidth().padding(12.dp), horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.CenterVertically) {
            Icon(Icons.AutoMirrored.Filled.MenuBook, contentDescription = null, modifier = Modifier.size(24.dp))
            Text("Nachlesen · keine Ausführung", style = MaterialTheme.typography.titleSmall)
        }
    }
}
