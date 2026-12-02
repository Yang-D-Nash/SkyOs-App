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
import androidx.compose.material.icons.automirrored.filled.HelpOutline
import androidx.compose.ui.semantics.Role
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.unit.dp
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R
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
        today.minusDays(1) -> stringResource(R.string.chat_inbox_yesterday)
        else -> activityDate.format(DateTimeFormatter.ofPattern(if (activityDate.year == today.year) "d MMM" else "d MMM yyyy", Locale.getDefault()))
    }
    val status = when (chat.status) {
        "blocked" -> stringResource(R.string.chat_inbox_blocked)
        "pending" -> stringResource(if (chat.incoming) R.string.chat_inbox_request_incoming else R.string.chat_inbox_request_outgoing)
        "active" -> if (hasDraft) stringResource(R.string.chat_inbox_draft) else ""
        else -> stringResource(R.string.chat_inbox_status_unknown)
    }
    val activityAccessibilityLabel = stringResource(R.string.chat_inbox_last_activity,
        DateFormat.getDateTimeInstance(DateFormat.SHORT, DateFormat.SHORT).format(Date(chat.updatedAt)))
    // Keep the contact identity visible in request/draft/blocked states, as on iOS.
    val detail = if (status.isEmpty()) "@${chat.peer.handle}" else "$status · @${chat.peer.handle}"
    val statusIcon = when (chat.status) {
        "blocked" -> Icons.Default.Block
        "pending" -> if (chat.incoming) Icons.Default.MailOutline else Icons.Default.Schedule
        "active" -> if (hasDraft) Icons.Default.Edit else null
        else -> Icons.AutoMirrored.Filled.HelpOutline
    }
    Surface(Modifier.fillMaxWidth().skydownPressable(interaction)
        .clickable(interactionSource = interaction, indication = LocalIndication.current, role = Role.Button, onClick = onOpen),
        color = Color.Transparent, tonalElevation = 0.dp) {
        Row(Modifier.padding(vertical = 12.dp), verticalAlignment = Alignment.CenterVertically,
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
                        modifier = Modifier.semantics { contentDescription = activityAccessibilityLabel })
                } else Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text(chat.peer.name, style = MaterialTheme.typography.titleMedium, maxLines = 2, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f))
                    Text(activityText,
                        style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                        modifier = Modifier.semantics { contentDescription = activityAccessibilityLabel })
                }
                Row(horizontalArrangement = Arrangement.spacedBy(5.dp), verticalAlignment = Alignment.CenterVertically) {
                    val statusColor = if (hasDraft && chat.status == "active") MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant
                    if (statusIcon != null) Icon(statusIcon, contentDescription = null, tint = statusColor, modifier = Modifier.size(14.dp))
                    Text(detail, style = MaterialTheme.typography.bodyMedium, color = statusColor,
                        modifier = Modifier.weight(1f), maxLines = if (largeText) Int.MAX_VALUE else 2,
                        overflow = TextOverflow.Ellipsis)
                }
            }
        }
    }
}
