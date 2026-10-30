package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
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
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.ui.viewmodel.ChatAdministrationViewModel

@Composable
fun ChatOperationsScreen(model: ChatAdministrationViewModel, onClose: () -> Unit) {
    val state by model.state.collectAsStateWithLifecycle()
    var values by remember { mutableStateOf<Map<String, String>>(emptyMap()) }
    var note by remember { mutableStateOf("") }
    var pause by remember { mutableStateOf(false) }
    val fields = listOf("dailyActions" to "Appweit: Aktionen pro Tag", "dailySendAttempts" to "Appweit: Sendeversuche pro Tag",
        "perUserDailyActions" to "Pro Konto: Aktionen pro Tag", "perUserDailySendAttempts" to "Pro Konto: Sendeversuche pro Tag")
    fun reload() { model.operations { values = it.policy.mapValues { row -> row.value.toString() } } }
    LaunchedEffect(model) { reload() }
    val parsed = values.mapValues { it.value.toLongOrNull() }
    val valid = fields.all { (parsed[it.first] ?: 0) > 0 } && note.isNotBlank() && note.length <= 300
    Column(Modifier.fillMaxSize().safeDrawingPadding().verticalScroll(rememberScrollState()).padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Row {
            Text("Chatbetrieb", style = MaterialTheme.typography.titleLarge, modifier = Modifier.weight(1f))
            TextButton(onClick = onClose) { Text("Zurück") }
        }
        state.error?.let { Text(it, color = MaterialTheme.colorScheme.error) }
        if (state.busy) LinearProgressIndicator(Modifier.fillMaxWidth())
        state.operations?.let { snapshot ->
            Text("Chatfreigabe: ${if (snapshot.enabled) "Aktiviert" else "Pausiert / nicht freigegeben"}")
            Text("Moderation bereit: ${if (snapshot.moderationReady) "Ja" else "Nein"}")
            Text("Löschung bereit: ${if (snapshot.deletionReady) "Ja" else "Nein"}")
            if (snapshot.lockdown) Text("Übergeordnete Schreibsperre aktiv")
            Text("Verbrauch · ${snapshot.day} UTC", style = MaterialTheme.typography.titleMedium)
            Text("Zugelassene Aktionen: ${snapshot.actions?.toString() ?: "Unbekannt"}")
            Text("Sendeversuche: ${snapshot.sendAttempts?.toString() ?: "Unbekannt"}")
            Text("Aktionszahlen, keine Kostenabrechnung. Sicherheitsaktionen, abgewiesene Aufrufe und direkte Live-Lesezugriffe sind nicht enthalten.", style = MaterialTheme.typography.bodySmall)
            for ((key, label) in fields) OutlinedTextField(values[key].orEmpty(), { values = values + (key to it) }, label = { Text(label) },
                enabled = !state.busy, singleLine = true, modifier = Modifier.fillMaxWidth())
            Text("Grenzen greifen mit bis zu 15 Sekunden Cacheverzögerung. Der heutige Verbrauch wird nicht zurückgesetzt.", style = MaterialTheme.typography.bodySmall)
            OutlinedTextField(note, { note = it }, label = { Text("Begründung (Pflicht)") }, minLines = 2, modifier = Modifier.fillMaxWidth())
            Button(onClick = { model.operations("saveLimits", parsed.mapValues { requireNotNull(it.value) }, note) { note = "" } }, enabled = valid && !state.busy) { Text("Grenzen speichern") }
            TextButton(onClick = { pause = true }, enabled = !state.busy && note.isNotBlank() && note.length <= 300) { Text("Chat pausieren") }
            Text("Kein KI-/Activepieces-Lauf pro Nachricht. Firebasekosten sind nicht angebunden; kein Eurodeckel. Erstfreischaltung ist hier bewusst nicht möglich.", style = MaterialTheme.typography.bodySmall)
        }
        TextButton(onClick = ::reload, enabled = !state.busy) { Text("Serverstand neu laden") }
    }
    if (pause) AlertDialog(onDismissRequest = { pause = false }, title = { Text("Neue Chataktionen pausieren?") },
        text = { Text("Moderation und Kontolöschung bleiben erreichbar. Laufende Aufrufe können noch abschließen.") },
        confirmButton = { TextButton(onClick = { model.operations("pause", note = note) { note = "" }; pause = false }, enabled = !state.busy) { Text("Pausieren") } },
        dismissButton = { TextButton(onClick = { pause = false }) { Text("Abbrechen") } })
}
