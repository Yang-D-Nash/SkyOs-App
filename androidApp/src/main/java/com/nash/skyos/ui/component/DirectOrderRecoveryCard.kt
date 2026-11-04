package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

/** Native presentation only: no transport until the original intent is explicitly confirmed. */
@Composable
fun DirectOrderRecoveryCard(context: String, requestID: String?, summary: String, message: String?, busy: Boolean,
    canResume: Boolean, onRefresh: () -> Unit, onResume: (String) -> Unit, onOrders: () -> Unit) {
    var confirmation by remember(context, requestID) { mutableStateOf<String?>(null) }
    confirmation?.let { expected ->
        AlertDialog(onDismissRequest = { if (!busy) confirmation = null }, title = { Text("Ursprüngliche Bestellanfrage fortsetzen?") },
            text = { Text("Ist sie noch nicht angenommen, kann dadurch die gezeigte Bestellung angelegt werden. Es gelten die gesicherten Angaben oben, nicht zwischenzeitliche Formularänderungen. Das ist keine Zahlungsbestätigung. Es wird dieselbe Vorgangs-ID verwendet.") },
            confirmButton = { TextButton(enabled = canResume && !busy, onClick = {
                confirmation = null
                if (requestID == expected) onResume(expected)
            }) { Text("Ursprüngliche Anfrage senden") } },
            dismissButton = { TextButton(onClick = { confirmation = null }, enabled = !busy) { Text("Abbrechen") } })
    }
    SkydownCard(appearance = SkydownPanelAppearance.Quiet) {
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("Gesicherte Bestellanfrage", style = MaterialTheme.typography.titleMedium)
            Text(summary)
            Text(message ?: "Diese ursprüngliche Anfrage ist noch gesichert. Fortsetzen verwendet dieselbe Vorgangs-ID, nicht eine neue Bestellung.")
            BrandActionButton("Gesicherte Anfrage fortsetzen", { confirmation = requestID },
                accent = MaterialTheme.colorScheme.primary, enabled = canResume && !busy, isLoading = busy, modifier = Modifier.fillMaxWidth())
            TextButton(onClick = onRefresh, enabled = !busy) { Text("Sicherung erneut laden") }
            TextButton(onClick = onOrders) { Text("Bestellungen ansehen") }
        }
    }
}
