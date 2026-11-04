package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Column
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable

@Composable
fun DirectChatSupportLinks(canSupport: Boolean, owner: Boolean,
    onFAQ: () -> Unit, onSupport: (String) -> Unit, onModeration: () -> Unit) {
    Column {
        TextButton(onClick = onFAQ) { Text("FAQ-Helfer · sofortige App-Hilfe") }
        TextButton(onClick = { onSupport("listMine") }) { Text("Kontakt & Support") }
        if (canSupport) TextButton(onClick = { onSupport("assigned") }) { Text("Support-Arbeitsplatz") }
        if (owner) TextButton(onClick = { onSupport("queue") }) { Text("Support-Eingang") }
        if (owner) TextButton(onClick = onModeration) { Text("Chat-Meldungen & Betrieb") }
    }
}
