package com.nash.skyos.ui.screen

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.FilterChip
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.ui.viewmodel.ChatAdministrationViewModel

@Composable
fun ChatAdministrationScreen(model: ChatAdministrationViewModel, onOperations: () -> Unit,
    onSupport: () -> Unit, onClose: () -> Unit) {
    val state by model.state.collectAsStateWithLifecycle()
    var showResolved by rememberSaveable { mutableStateOf(false) }
    var selected by rememberSaveable { mutableStateOf<String?>(null) }
    var note by rememberSaveable(selected) { mutableStateOf("") }
    var decision by remember { mutableStateOf<String?>(null) }
    LaunchedEffect(model) { model.reports() }
    BackHandler(selected != null) { selected = null }
    Column(Modifier.fillMaxSize().safeDrawingPadding().padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Row {
            Text(if (selected == null) "Chat-Meldungen" else "Meldung prüfen", style = MaterialTheme.typography.titleLarge, modifier = Modifier.weight(1f))
            TextButton(onClick = { if (selected == null) onClose() else selected = null }) { Text("Zurück") }
        }
        if (state.busy) LinearProgressIndicator(Modifier.fillMaxWidth())
        state.error?.let { Text(it, color = MaterialTheme.colorScheme.error) }
        LazyColumn(verticalArrangement = Arrangement.spacedBy(12.dp)) {
            if (selected == null) {
                item {
                    TextButton(onClick = onSupport) { Text("Support-Eingang") }
                    TextButton(onClick = onOperations) { Text("Chatbetrieb & Tageslimits") }
                    Text("Nur ausdrücklich gemeldete Ausschnitte. Kein Zugriff auf vollständige private Chats.", style = MaterialTheme.typography.bodySmall)
                    Row {
                        FilterChip(!showResolved, { showResolved = false }, label = { Text("Offen") })
                        Spacer(Modifier.width(8.dp))
                        FilterChip(showResolved, { showResolved = true }, label = { Text("Bearbeitet") })
                    }
                    TextButton(onClick = { model.reports() }, enabled = !state.busy) { Text("Serverstand neu laden") }
                }
                val filtered = state.reports.filter { (it.status == "resolved") == showResolved }
                if (state.loaded && filtered.isEmpty()) item { Text("Keine passenden Meldungen in den geladenen Einträgen.") }
                items(filtered, key = { it.id }) { report ->
                    OutlinedButton(onClick = { selected = report.id; model.open(report.id) }, enabled = !state.busy, modifier = Modifier.fillMaxWidth()) { Text(report.reason) }
                }
                if (state.cursor != null) item { TextButton(onClick = { model.reports(true) }, enabled = !state.busy) { Text("Weitere Meldungen laden") } }
            } else {
                val report = state.detail?.takeIf { it.id == selected }
                if (report != null) {
                    item {
                        Text(report.reason, style = MaterialTheme.typography.titleMedium)
                        Text("Übermittelter Ausschnitt · maximal 5 Nachrichten", style = MaterialTheme.typography.labelMedium)
                        if (report.excerpt.isEmpty()) Text("Keine Nachrichten übermittelt.")
                    }
                    items(report.excerpt.indices.toList()) { index ->
                        val message = report.excerpt[index]
                        Column {
                            Text(if (message.reported) "Gemeldeter Kontakt" else "Meldende Person", style = MaterialTheme.typography.labelSmall)
                            Text(message.text)
                        }
                    }
                    item {
                        if (report.status == "open") {
                            OutlinedTextField(note, { note = it }, label = { Text("Begründung dokumentieren") }, minLines = 3, maxLines = 6, modifier = Modifier.fillMaxWidth())
                            val valid = !state.busy && note.isNotBlank() && note.length <= 500
                            TextButton(onClick = { decision = "dismiss" }, enabled = valid) { Text("Ohne Kontosperre abschließen") }
                            TextButton(onClick = { decision = "suspend" }, enabled = valid) { Text("Chatkonto sperren und abschließen") }
                            Text("Eine Chatkontosperre betrifft Kontaktanfragen und Nachrichten, nicht Shop oder übrige App. Entsperren benötigt derzeit Support.", style = MaterialTheme.typography.bodySmall)
                        } else {
                            Text(if (report.decision == "suspend") "Chatkonto gesperrt" else "Ohne Kontosperre abgeschlossen")
                            report.note?.let { Text(it) }
                        }
                        TextButton(onClick = { model.open(report.id) }, enabled = !state.busy) { Text("Stand neu laden") }
                    }
                }
            }
        }
    }
    decision?.let { value -> AlertDialog(onDismissRequest = { decision = null }, title = { Text("Prüfergebnis speichern?") },
        text = { Text(if (value == "suspend") "Das gemeldete Chatkonto wird gesperrt. Diese Aktion wird serverseitig dokumentiert." else "Meldung ohne Kontosperre abschließen.") },
        confirmButton = { TextButton(onClick = { model.resolve(value, note) { selected = null }; decision = null }, enabled = !state.busy) { Text("Bestätigen") } },
        dismissButton = { TextButton(onClick = { decision = null }) { Text("Abbrechen") } }) }
}
