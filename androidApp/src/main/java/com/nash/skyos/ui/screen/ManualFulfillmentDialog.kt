package com.nash.skyos.ui.screen

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.ViewModelStore
import androidx.lifecycle.ViewModelStoreOwner
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.ui.viewmodel.ManualFulfillmentViewModel
import java.text.DateFormat
import java.util.Date

@Composable
fun ManualFulfillmentDialog(orderID: String, onClose: () -> Unit) {
    val owner = remember(orderID) { object : ViewModelStoreOwner { override val viewModelStore = ViewModelStore() } }
    DisposableEffect(owner) { onDispose { owner.viewModelStore.clear() } }
    val factory = remember(orderID) { object : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T = ManualFulfillmentViewModel(orderID) as T
    } }
    val model: ManualFulfillmentViewModel = viewModel(viewModelStoreOwner = owner, key = "manual-$orderID", factory = factory)
    val state by model.state.collectAsStateWithLifecycle()
    var confirmation by remember { mutableStateOf<String?>(null) }
    var showCosts by remember { mutableStateOf(false) }
    fun close() { if (!state.busy) { if (state.dirty) confirmation = "close" else onClose() } }
    Dialog(onDismissRequest = { close() }, properties = DialogProperties(usePlatformDefaultWidth = false, dismissOnBackPress = false)) {
        BackHandler { close() }
        Surface(modifier = Modifier.fillMaxSize()) {
            Column(Modifier.padding(20.dp).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Text("Manuelle Abwicklung", style = MaterialTheme.typography.headlineSmall)
                Text(orderID, style = MaterialTheme.typography.labelMedium)
                Text("Erst extern bei PODpartner bestellen, dann hier dokumentieren. Diese Ansicht bestellt und bezahlt nichts.")
                if (state.busy) CircularProgressIndicator()
                state.message?.let { Text(it, color = MaterialTheme.colorScheme.primary) }
                if (!state.invalidated) {
                    Text("Bearbeitung · Revision ${state.revision}", style = MaterialTheme.typography.titleMedium)
                    com.nash.skyos.ui.component.ManualFulfillmentStatusPicker(state.draft.status, state.saved?.status ?: "preparing", state.loaded && !state.busy) { value -> model.edit { it.copy(status = value) } }
                    Text("Schritte einzeln speichern. Keine Rücksetzung; falsche externe Referenzen sind ein Supportfall.")
                    @Composable fun field(label: String, value: String, change: (String) -> Unit) {
                        OutlinedTextField(value, change, label = { Text(label) }, modifier = Modifier.fillMaxWidth(),
                            enabled = state.loaded && !state.busy, singleLine = true)
                    }
                    field("PODpartner-Bestellnummer", state.draft.reference) { value -> model.edit { it.copy(reference = value) } }
                    TextButton(onClick = { showCosts = !showCosts }) { Text(if (showCosts) "Private Kosten zuklappen" else "Private Kosten bearbeiten (optional)") }
                    if (showCosts) {
                        field("Kostenwährung (z. B. EUR)", state.draft.currency) { value -> model.edit { it.copy(currency = value) } }
                        field("Produktion", state.draft.production) { value -> model.edit { it.copy(production = value) } }
                        field("Lieferantenversand", state.draft.shipping) { value -> model.edit { it.copy(shipping = value) } }
                        field("Weitere Kosten / Abgaben", state.draft.other) { value -> model.edit { it.copy(other = value) } }
                        Text("Leer = unbekannt, 0 = ausdrücklich keine Kosten. Belegwährung verwenden. Keine Vorsteueraufteilung oder endgültige Gewinnabrechnung.")
                    }
                    com.nash.skyos.ui.component.ManualFulfillmentCarrierPicker(state.draft.carrier, state.loaded && !state.busy) { value -> model.edit { it.copy(carrier = value) } }
                    field("Sendungsnummer", state.draft.tracking) { value -> model.edit { it.copy(tracking = value) } }
                    field("Tracking-Link (HTTPS)", state.draft.trackingURL) { value -> model.edit { it.copy(trackingURL = value) } }
                    Text("Vorschau für den Kunden: ${com.nash.skyos.data.ManualFulfillmentPresentation.title(state.draft.status)}", style = MaterialTheme.typography.titleMedium)
                    if (state.draft.tracking.isNotBlank()) Text("Sendungsnummer: ${state.draft.tracking}")
                    Text("Erst Speichern aktualisiert die Bestellung. Bei freigegebenen Benachrichtigungen kann danach ein Hinweis versendet werden. Der Picker bestellt und bezahlt nichts.", style = MaterialTheme.typography.bodySmall)
                    Button(onClick = model::save, enabled = state.loaded && !state.busy && state.dirty) { Text("Änderungen dokumentieren") }
                    TextButton(onClick = { if (state.dirty) confirmation = "reload" else model.load() }, enabled = !state.busy) { Text("Serverstand neu laden") }
                    Text("Historie", style = MaterialTheme.typography.titleMedium)
                    state.historyMessage?.let { Text(it) }
                    if (state.history.isEmpty()) Text("Keine Historie geladen.")
                    state.history.forEach { entry ->
                        Column {
                            Text("Revision ${entry.revision} · ${entry.status}")
                            Text(entry.timestamp?.let { DateFormat.getDateTimeInstance().format(Date(it)) } ?: "Zeit unbekannt")
                            Text("Bearbeiter-ID: ${entry.actor}", style = MaterialTheme.typography.bodySmall)
                            if (entry.reference.isNotBlank()) Text("PODpartner: ${entry.reference}")
                            if (entry.tracking.isNotBlank()) Text("Sendung: ${entry.tracking}")
                        }
                    }
                    Text("Admin-Benachrichtigung", style = MaterialTheme.typography.titleMedium)
                    Text(state.notification)
                    Text("Keine Nachsendung durch Neu laden. Bei unklarer Antwort Zustellung manuell klären.")
                }
                TextButton(onClick = { close() }, enabled = !state.busy) { Text("Schließen") }
            }
        }
        if (confirmation != null) AlertDialog(
            onDismissRequest = { confirmation = null }, title = { Text("Eingaben verwerfen?") },
            text = { Text("Nicht gespeicherte Änderungen gehen verloren. Eine externe PODpartner-Bestellung wird dadurch nicht storniert.") },
            confirmButton = { TextButton(onClick = { val action = confirmation; confirmation = null; if (action == "close") onClose() else model.load() }) { Text("Verwerfen") } },
            dismissButton = { TextButton(onClick = { confirmation = null }) { Text("Abbrechen") } },
        )
    }
}
