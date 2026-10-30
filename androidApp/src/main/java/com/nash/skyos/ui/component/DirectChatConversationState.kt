package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ChatBubbleOutline
import androidx.compose.material.icons.filled.ErrorOutline
import androidx.compose.material.icons.filled.PersonOutline
import androidx.compose.material.icons.filled.Block
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.nash.skyos.model.chat.ChatSummary

@Composable
fun DirectChatRelationshipCard(chat: ChatSummary, busy: Boolean, accountDisabled: Boolean,
    onAccept: () -> Unit, onBlock: () -> Unit) {
    val pending = chat.status == "pending"
    val title = if (pending) {
        if (chat.incoming) "Du entscheidest, wer dir schreibt" else "Anfrage gesendet"
    } else if (chat.status == "blocked") "Kontakt blockiert" else "Gespräch nicht verfügbar"
    val explanation = if (pending) {
        if (chat.incoming) "${chat.peer.name} möchte mit dir schreiben. Nachrichten sind erst nach deiner Annahme möglich."
        else "Sobald ${chat.peer.name} annimmt, könnt ihr hier schreiben. Du musst keine weitere Anfrage senden."
    } else if (chat.status == "blocked") "Nachrichten sind gesperrt. Entsperren ist derzeit nicht verfügbar."
    else "Aktualisiere das Gespräch, um den aktuellen Status zu laden."
    Surface(Modifier.fillMaxWidth().padding(16.dp), shape = RoundedCornerShape(18.dp), tonalElevation = 1.dp) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Icon(if (pending) Icons.Default.PersonOutline else Icons.Default.Block, null, tint = MaterialTheme.colorScheme.primary)
            Text(title, style = MaterialTheme.typography.titleMedium)
            Text(explanation, style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
            if (pending) {
                if (chat.incoming) Button(onClick = onAccept, enabled = !busy && !accountDisabled) { Text("Anfrage annehmen") }
                OutlinedButton(onClick = onBlock, enabled = !busy,
                    colors = ButtonDefaults.outlinedButtonColors(contentColor = MaterialTheme.colorScheme.error)) { Text("Kontakt blockieren") }
            }
        }
    }
}

@Composable
fun DirectChatEmptyConversation(busy: Boolean, failed: Boolean) {
    Column(Modifier.fillMaxWidth().padding(24.dp), horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(12.dp)) {
        if (busy) CircularProgressIndicator(Modifier.size(24.dp))
        else Icon(if (failed) Icons.Default.ErrorOutline else Icons.Default.ChatBubbleOutline, null, Modifier.size(28.dp))
        Text(if (busy) "Nachrichten werden geladen …" else if (failed) "Bitte prüfe den Chat-Hinweis" else "Euer Gespräch beginnt hier",
            style = MaterialTheme.typography.titleMedium, textAlign = TextAlign.Center)
        if (!busy) Text(if (failed) "Oben findest du die Erklärung. Dein Entwurf bleibt erhalten."
            else "Sag Hallo. Deine Nachricht wird erst gesendet, wenn du auf den Sendepfeil tippst.",
            style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant, textAlign = TextAlign.Center)
    }
}
