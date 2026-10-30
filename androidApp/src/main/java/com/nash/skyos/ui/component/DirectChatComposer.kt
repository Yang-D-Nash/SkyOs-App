package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowUpward
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.FilledIconButton
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.unit.dp

/** Presentation only: account-bound drafts and idempotent sends stay in the feature state. */
@Composable
fun DirectChatComposer(draft: String, busy: Boolean, sending: Boolean,
    onDraft: (String) -> Unit, onSend: () -> Unit) {
    val remaining = 2000 - draft.length
    Surface(tonalElevation = 2.dp) {
        Column(Modifier.fillMaxWidth().imePadding().padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Row(verticalAlignment = Alignment.Bottom, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                OutlinedTextField(value = draft, onValueChange = onDraft,
                    modifier = Modifier.weight(1f), placeholder = { Text("Nachricht") },
                    minLines = 1, maxLines = 5, shape = RoundedCornerShape(18.dp), isError = remaining < 0,
                    keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences))
                FilledIconButton(onClick = onSend, shape = CircleShape, modifier = Modifier.size(48.dp),
                    enabled = !busy && !sending && draft.isNotBlank() && remaining >= 0) {
                    if (sending) CircularProgressIndicator(Modifier.size(22.dp).semantics { contentDescription = "Wird gesendet" }, strokeWidth = 2.dp)
                    else Icon(Icons.Default.ArrowUpward, "Nachricht senden")
                }
            }
            if (remaining < 0) Text("Maximal 2.000 Zeichen. Kürze die Nachricht vor dem Senden.",
                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.error,
                modifier = Modifier.semantics { liveRegion = LiveRegionMode.Polite })
            else if (remaining <= 200) Text("${draft.length} / 2000", style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant)
            if (sending) Text("Wird gesendet … Bei einem Fehler bleibt dein Entwurf erhalten.",
                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.semantics { liveRegion = LiveRegionMode.Polite })
        }
    }
}
