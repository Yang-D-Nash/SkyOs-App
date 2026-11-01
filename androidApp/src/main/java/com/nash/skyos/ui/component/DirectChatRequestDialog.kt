package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.unit.dp
import com.nash.skyos.model.chat.DirectChatRecipient

@Composable
fun DirectChatRequestDialog(recipient: String, ownHandle: String?, busy: Boolean, error: String?,
    onChange: (String) -> Unit, onSend: () -> Unit, onClose: () -> Unit) {
    val issue = DirectChatRecipient.issue(recipient, ownHandle)
    AlertDialog(onDismissRequest = { if (!busy) onClose() }, title = { Text("Neuer Chat") }, text = {
        Column(Modifier.heightIn(max = 360.dp).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text("Wem möchtest du schreiben?", style = MaterialTheme.typography.titleSmall)
            SkydownPremiumTextField(recipient, onChange, label = "Exakter Chatname",
                placeholderContent = { Text("@skydown_22") }, singleLine = true, enabled = !busy,
                keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.None, autoCorrectEnabled = false))
            Text("Ein führendes @ kannst du mitkopieren. Es gibt kein öffentliches Nutzerverzeichnis.", style = MaterialTheme.typography.bodySmall)
            if (recipient.isNotEmpty() && issue != null) Text(issue, style = MaterialTheme.typography.bodySmall)
            Text("Der Kontakt muss deine Anfrage annehmen, bevor Nachrichten möglich sind.", style = MaterialTheme.typography.bodyMedium)
            if (error != null) Text(error, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.error)
        }
    }, confirmButton = {
        TextButton(onClick = onSend, enabled = !busy && issue == null) {
            if (busy) CircularProgressIndicator(Modifier.size(18.dp), strokeWidth = 2.dp)
            Text(if (busy) "Anfrage wird gesendet …" else "Anfrage senden")
        }
    }, dismissButton = { TextButton(onClick = onClose, enabled = !busy) { Text("Abbrechen") } })
}
