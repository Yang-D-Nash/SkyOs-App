package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ChatBubbleOutline
import androidx.compose.material.icons.filled.ErrorOutline
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import kotlinx.coroutines.delay
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.model.chat.ChatSummary
import com.nash.skyos.ui.theme.skydownCardBackground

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
    Surface(Modifier.fillMaxWidth().padding(16.dp), shape = RoundedCornerShape(18.dp),
        color = MaterialTheme.colorScheme.skydownCardBackground(), border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant)) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            SkydownLottieAccent(if (busy) SkydownLottieCue.Pending else if (pending) SkydownLottieCue.Guidance else SkydownLottieCue.Attention,
                if (!busy && !pending) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.primary, Modifier.size(24.dp))
            Text(title, style = MaterialTheme.typography.titleMedium, modifier = Modifier.semantics { heading() })
            Text(explanation, style = MaterialTheme.typography.bodyLarge, color = MaterialTheme.colorScheme.onSurfaceVariant)
            if (pending) {
                if (chat.incoming) BrandActionButton("Anfrage annehmen", onClick = {
                    if (pending && chat.incoming && !busy && !accountDisabled) onAccept()
                }, accent = MaterialTheme.colorScheme.primary, enabled = !busy && !accountDisabled, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp))
                BrandActionButton("Kontakt blockieren", onClick = { if (pending && !busy) onBlock() },
                    accent = MaterialTheme.colorScheme.error, enabled = !busy, filled = false, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp))
            }
        }
    }
}

@Composable
fun DirectChatEmptyConversation(busy: Boolean, failed: Boolean) {
    // Opening stays calm: no loading panel for the first moment while cached messages arrive.
    var settled by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) { delay(600); settled = true }
    if (busy && !failed && !settled) return
    val cue = if (busy) SkydownLottieCue.Pending else if (failed) SkydownLottieCue.Attention else SkydownLottieCue.Guidance
    val tint = if (failed && !busy) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.primary
    val indicator: @Composable () -> Unit = { SkydownLottieAccent(cue, tint, Modifier.size(24.dp)) }
    SkydownPremiumStatePanel(
        title = if (busy) "Gespräch wird aktualisiert …" else if (failed) "Noch keine Nachrichten sichtbar" else "Euer Gespräch beginnt hier",
        body = if (busy) "Bitte warte auf die Rückmeldung des laufenden Vorgangs." else if (failed)
            "Prüfe den Hinweis über dem Gespräch. Eine fehlgeschlagene Aktion wird nicht automatisch wiederholt."
            else "Sag Hallo. Deine Nachricht wird erst gesendet, wenn du auf den Sendepfeil tippst.",
        modifier = Modifier.fillMaxWidth().padding(vertical = 8.dp),
        icon = if (failed) Icons.Default.ErrorOutline else Icons.Default.ChatBubbleOutline,
        loading = busy,
        tone = if (failed && !busy) SkydownFeedbackTone.Error else SkydownFeedbackTone.Neutral,
        activityIndicator = if (busy) indicator else null,
        statusIndicator = if (busy) null else indicator,
    )
}
