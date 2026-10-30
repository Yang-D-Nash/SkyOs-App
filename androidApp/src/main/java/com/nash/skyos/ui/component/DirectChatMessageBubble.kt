package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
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
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.unit.dp
import com.nash.skyos.model.chat.ChatMessage
import java.text.DateFormat
import java.util.Date

@Composable
fun DirectChatMessageBubble(message: ChatMessage, peerName: String, highlighted: Boolean = false) {
    Row(Modifier.fillMaxWidth().padding(start = if (message.own) 40.dp else 0.dp,
        end = if (message.own) 0.dp else 40.dp), horizontalArrangement = if (message.own) Arrangement.End else Arrangement.Start) {
        Surface(shape = RoundedCornerShape(18.dp),
            border = if (highlighted) BorderStroke(2.dp, MaterialTheme.colorScheme.primary) else null,
            color = if (message.own) MaterialTheme.colorScheme.primaryContainer else MaterialTheme.colorScheme.surfaceContainerHigh,
            modifier = Modifier.widthIn(max = 320.dp)) {
            Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                SelectionContainer { Text(message.text, modifier = Modifier.semantics {
                    contentDescription = "${if (message.own) "Du" else peerName}: ${message.text}. " + DateFormat.getDateTimeInstance(DateFormat.SHORT, DateFormat.SHORT).format(Date(message.sentAt))
                    selected = highlighted
                }) }
                Box(Modifier.align(androidx.compose.ui.Alignment.End)) { DirectChatMessageActions(message.text, message.sentAt) }
            }
        }
    }
}
