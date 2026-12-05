package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.unit.dp
import com.nash.skyos.data.ManualFulfillmentHistory
import com.nash.skyos.data.ManualFulfillmentPresentation
import java.text.DateFormat
import java.util.Date
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Read-only operational detail. Refresh actions do not replace the editor draft. */
@Composable
internal fun ManualFulfillmentHistorySection(entries: List<ManualFulfillmentHistory>, loading: Boolean,
    message: String?, enabled: Boolean, onRefresh: () -> Unit) {
    var expanded by remember { mutableStateOf(false) }
    FulfillmentEditorSection("Bearbeitungshistorie") {
        VideoDisclosureSection("Gespeicherte Bearbeitung anzeigen", expanded, { expanded = !expanded }) {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                if (loading) SkydownPremiumStatePanel(title = "Bearbeitungshistorie wird geladen",
                    body = "Vorhandene Einträge bleiben sichtbar. Dein Entwurf und die Bestellung werden nicht geändert.", loading = true)
                message?.let { Text(it, style = MaterialTheme.typography.bodySmall) }
                if (entries.isEmpty() && !loading && message == null) Text(stringResource(R.string.manual_fulfillment_auxiliary_sections_no_documented_edits_visible))
                entries.forEach { entry ->
                    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(stringResource(R.string.manual_fulfillment_auxiliary_sections_revision, entry.revision, ManualFulfillmentPresentation.title(entry.status)))
                        Text(entry.timestamp?.let { DateFormat.getDateTimeInstance().format(Date(it)) } ?: "Zeit unbekannt",
                            style = MaterialTheme.typography.bodySmall)
                        Text(stringResource(R.string.manual_fulfillment_auxiliary_sections_editor_id, entry.actor), style = MaterialTheme.typography.bodySmall)
                        if (entry.reference.isNotBlank()) Text(stringResource(R.string.manual_fulfillment_auxiliary_sections_podpartner, entry.reference))
                        if (entry.tracking.isNotBlank()) Text(stringResource(R.string.manual_fulfillment_auxiliary_sections_shipment, entry.tracking))
                    }
                }
                TextButton(onClick = onRefresh, enabled = enabled && !loading) { Text(stringResource(R.string.manual_fulfillment_auxiliary_sections_refresh_history)) }
                Text(stringResource(R.string.manual_fulfillment_auxiliary_sections_documents_entries_in_the), style = MaterialTheme.typography.bodySmall)
            }
        }
    }
}

@Composable
internal fun ManualFulfillmentNotificationSection(status: String, loading: Boolean, message: String?,
    enabled: Boolean, onRefresh: () -> Unit) {
    var expanded by remember { mutableStateOf(false) }
    FulfillmentEditorSection("Admin-Benachrichtigung") {
        VideoDisclosureSection("Zustellprotokoll anzeigen", expanded, { expanded = !expanded }) {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Text(status)
                if (loading) SkydownPremiumStatePanel(title = "Zustellprotokoll wird geladen",
                    body = "Es wird nur der gespeicherte Versandstatus gelesen, keine Nachricht erneut versendet.", loading = true)
                message?.let { Text(it, style = MaterialTheme.typography.bodySmall) }
                TextButton(onClick = onRefresh, enabled = enabled && !loading) { Text(stringResource(R.string.manual_fulfillment_auxiliary_sections_check_delivery_status)) }
                Text(stringResource(R.string.manual_fulfillment_auxiliary_sections_refreshing_doesn_t_resend), style = MaterialTheme.typography.bodySmall)
            }
        }
    }
}
