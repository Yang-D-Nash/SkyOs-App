package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.data.ManualFulfillmentHistory
import com.nash.skyos.data.ManualFulfillmentPresentation
import java.text.DateFormat
import java.util.Date

/** Read-only operational detail. Refresh actions do not replace the editor draft. */
@Composable
internal fun ManualFulfillmentHistorySection(entries: List<ManualFulfillmentHistory>, loading: Boolean,
    message: String?, enabled: Boolean, onRefresh: () -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Text("Bearbeitungshistorie", style = MaterialTheme.typography.titleMedium, modifier = Modifier.semantics { heading() })
        if (loading) SkydownPremiumStatePanel(title = "Bearbeitungshistorie wird geladen",
            body = "Vorhandene Einträge bleiben sichtbar. Dein Entwurf und die Bestellung werden nicht geändert.", loading = true)
        message?.let { Text(it, style = MaterialTheme.typography.bodySmall) }
        if (entries.isEmpty() && !loading && message == null) Text("Noch keine dokumentierte Bearbeitung sichtbar. Das ist kein Beleg für eine fehlende externe Bestellung.")
        entries.forEach { entry ->
            Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text("Revision ${entry.revision} · ${ManualFulfillmentPresentation.title(entry.status)}")
                Text(entry.timestamp?.let { DateFormat.getDateTimeInstance().format(Date(it)) } ?: "Zeit unbekannt",
                    style = MaterialTheme.typography.bodySmall)
                Text("Bearbeiter-ID: ${entry.actor}", style = MaterialTheme.typography.bodySmall)
                if (entry.reference.isNotBlank()) Text("PODpartner: ${entry.reference}")
                if (entry.tracking.isNotBlank()) Text("Sendung: ${entry.tracking}")
            }
        }
        TextButton(onClick = onRefresh, enabled = enabled && !loading) { Text("Historie aktualisieren") }
        Text("Dokumentiert Eingaben in der App, nicht die tatsächliche Ausführung beim Lieferanten.", style = MaterialTheme.typography.bodySmall)
    }
}

@Composable
internal fun ManualFulfillmentNotificationSection(status: String, loading: Boolean, message: String?,
    enabled: Boolean, onRefresh: () -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Text("Admin-Benachrichtigung", style = MaterialTheme.typography.titleMedium, modifier = Modifier.semantics { heading() })
        Text(status)
        if (loading) SkydownPremiumStatePanel(title = "Zustellprotokoll wird geladen",
            body = "Es wird nur der gespeicherte Versandstatus gelesen, keine Nachricht erneut versendet.", loading = true)
        message?.let { Text(it, style = MaterialTheme.typography.bodySmall) }
        TextButton(onClick = onRefresh, enabled = enabled && !loading) { Text("Zustellstatus prüfen") }
        Text("Keine Nachsendung durch Aktualisieren. Bei unklarer Antwort Zustellung manuell klären.", style = MaterialTheme.typography.bodySmall)
    }
}
