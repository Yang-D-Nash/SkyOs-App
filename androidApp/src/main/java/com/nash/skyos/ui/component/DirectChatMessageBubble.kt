package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.Icon
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import com.nash.skyos.model.chat.ChatMessage
import java.text.DateFormat
import java.util.Date

@Composable
fun DirectChatMessageBubble(message: ChatMessage, peerName: String, highlighted: Boolean = false) {
    val largeType = LocalDensity.current.fontScale >= 1.5f
    val peerInset = if (largeType) 12.dp else 40.dp
    Row(Modifier.fillMaxWidth().padding(start = if (message.own) peerInset else 0.dp,
        end = if (message.own) 0.dp else peerInset), horizontalArrangement = if (message.own) Arrangement.End else Arrangement.Start) {
        Surface(shape = RoundedCornerShape(18.dp),
            border = if (highlighted) BorderStroke(2.dp, MaterialTheme.colorScheme.primary) else null,
            color = if (message.own) MaterialTheme.colorScheme.primaryContainer else MaterialTheme.colorScheme.surfaceContainerHigh,
            contentColor = if (message.own) MaterialTheme.colorScheme.onPrimaryContainer else MaterialTheme.colorScheme.onSurface,
            modifier = Modifier.widthIn(max = 320.dp)) {
            Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                SelectionContainer { Text(message.text, style = MaterialTheme.typography.bodyLarge, modifier = Modifier.semantics {
                    contentDescription = "${if (message.own) "Du" else peerName}: ${message.text}. " + DateFormat.getDateTimeInstance(DateFormat.SHORT, DateFormat.SHORT).format(Date(message.sentAt))
                    selected = highlighted
                }) }
                if (largeType) {
                    Column(Modifier.align(androidx.compose.ui.Alignment.End), horizontalAlignment = androidx.compose.ui.Alignment.End) {
                        if (message.own) DirectChatSendConfirmation()
                        DirectChatMessageActions(message.text, message.sentAt)
                    }
                } else {
                    Row(Modifier.align(androidx.compose.ui.Alignment.End), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        if (message.own) DirectChatSendConfirmation()
                        DirectChatMessageActions(message.text, message.sentAt)
                    }
                }
            }
        }
    }
}

@Composable
private fun DirectChatSendConfirmation() {
    Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(4.dp), modifier = Modifier.semantics(mergeDescendants = true) {
            stateDescription = "Vom Server bestätigt. Keine Zustell- oder Lesebestätigung."
        }) {
        Icon(Icons.Default.Check, contentDescription = null, modifier = Modifier.size(14.dp), tint = MaterialTheme.colorScheme.onSurfaceVariant)
        Text("Gesendet", style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}
