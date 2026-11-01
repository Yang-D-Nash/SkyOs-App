package com.nash.skyos.ui.component

import androidx.compose.foundation.clickable
import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Block
import androidx.compose.material.icons.filled.MailOutline
import androidx.compose.material.icons.filled.Schedule
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.ChatBubbleOutline
import androidx.compose.material.icons.automirrored.filled.HelpOutline
import androidx.compose.ui.semantics.Role
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.model.chat.ChatSummary
import java.text.DateFormat
import java.util.Date
import java.util.Locale
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.format.DateTimeFormatter

@Composable
fun DirectChatInboxRow(chat: ChatSummary, hasDraft: Boolean, onOpen: () -> Unit) {
    val interaction = remember(chat.id) { MutableInteractionSource() }
    val activityDate = Instant.ofEpochMilli(chat.updatedAt).atZone(ZoneId.systemDefault()).toLocalDate()
    val today = LocalDate.now()
    val largeText = LocalDensity.current.fontScale >= 1.3f
    val activityText = when (activityDate) {
        today -> DateFormat.getTimeInstance(DateFormat.SHORT).format(Date(chat.updatedAt))
        today.minusDays(1) -> "Gestern"
        else -> activityDate.format(DateTimeFormatter.ofPattern(if (activityDate.year == today.year) "d MMM" else "d MMM yyyy", Locale.getDefault()))
    }
    val status = when (chat.status) {
        "blocked" -> "Blockiert"
        "pending" -> if (chat.incoming) "Möchte mit dir schreiben" else "Wartet auf Annahme"
        "active" -> if (hasDraft) "Entwurf" else "Gespräch öffnen"
        else -> "Status unbekannt"
    }
    val statusIcon = when (chat.status) {
        "blocked" -> Icons.Default.Block
        "pending" -> if (chat.incoming) Icons.Default.MailOutline else Icons.Default.Schedule
        "active" -> if (hasDraft) Icons.Default.Edit else Icons.Default.ChatBubbleOutline
        else -> Icons.AutoMirrored.Filled.HelpOutline
    }
    Surface(Modifier.fillMaxWidth().skydownPressable(interaction)
        .clickable(interactionSource = interaction, indication = LocalIndication.current, role = Role.Button, onClick = onOpen),
        color = MaterialTheme.colorScheme.surface, shape = MaterialTheme.shapes.medium, tonalElevation = 0.dp) {
        Row(Modifier.padding(vertical = 12.dp, horizontal = 16.dp), verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            Surface(shape = CircleShape, color = MaterialTheme.colorScheme.primary.copy(alpha = 0.14f),
                modifier = Modifier.size(48.dp).clearAndSetSemantics {}) {
                Box(contentAlignment = Alignment.Center) {
                    if (chat.status == "blocked") Icon(Icons.Default.Block, null, tint = MaterialTheme.colorScheme.onSurfaceVariant)
                    else Text(chat.peer.name.codePoints().findFirst().let { if (it.isPresent) String(Character.toChars(it.asInt)).uppercase() else "" },
                        style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.primary)
                }
            }
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                if (largeText) {
                    Text(chat.peer.name, style = MaterialTheme.typography.titleMedium)
                    Text(activityText, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                        modifier = Modifier.semantics { contentDescription = "Letzte Aktivität " + DateFormat.getDateTimeInstance(DateFormat.SHORT, DateFormat.SHORT).format(Date(chat.updatedAt)) })
                } else Row(verticalAlignment = Alignment.CenterVertically) {
                    Text(chat.peer.name, style = MaterialTheme.typography.titleMedium, maxLines = 2, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f))
                    Text(activityText,
                        style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                        modifier = Modifier.semantics { contentDescription = "Letzte Aktivität " + DateFormat.getDateTimeInstance(DateFormat.SHORT, DateFormat.SHORT).format(Date(chat.updatedAt)) })
                }
                Row(horizontalArrangement = Arrangement.spacedBy(5.dp), verticalAlignment = Alignment.CenterVertically) {
                    val statusColor = if (hasDraft && chat.status == "active") MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant
                    Icon(statusIcon, contentDescription = null, tint = statusColor, modifier = Modifier.size(14.dp))
                    Text(status, style = MaterialTheme.typography.bodyMedium, color = statusColor)
                }
                Text("@${chat.peer.handle}", style = MaterialTheme.typography.labelSmall, maxLines = 1, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        }
    }
}
