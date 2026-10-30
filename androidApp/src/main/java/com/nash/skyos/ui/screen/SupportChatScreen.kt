package com.nash.skyos.ui.screen

import android.content.Intent
import android.net.Uri
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Checkbox
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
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
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.ui.component.DirectChatMessageBubble
import com.nash.skyos.ui.viewmodel.SupportChatViewModel

@Composable
fun SupportChatScreen(model: SupportChatViewModel, mode: String, uid: String,
    initialTicket: com.nash.skyos.model.chat.SupportTicket? = null, onClose: () -> Unit) {
    val state by model.state.collectAsStateWithLifecycle()
    val context = LocalContext.current
    var composing by rememberSaveable { mutableStateOf(false) }
    var title by rememberSaveable { mutableStateOf("") }
    var body by rememberSaveable { mutableStateOf("") }
    var live by rememberSaveable { mutableStateOf(false) }
    var target by rememberSaveable { mutableStateOf("") }
    var draft by rememberSaveable(state.selected?.id) { mutableStateOf("") }
    LaunchedEffect(model) { model.load() }
    var initialConsumed by remember(initialTicket?.id) { mutableStateOf(false) }
    LaunchedEffect(state.loaded, state.busy, initialTicket?.id) {
        if (state.loaded && !state.busy && !initialConsumed && initialTicket != null) { initialConsumed = true; model.open(initialTicket) }
    }
    BackHandler(state.selected != null) { model.back() }
    Column(Modifier.fillMaxSize().safeDrawingPadding().imePadding().padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
            Text(if (state.selected != null) "Supportunterhaltung" else when (mode) {
                "queue" -> "Support-Eingang"; "assigned" -> "Mir zugewiesen"; else -> "Kontakt & Support"
            }, style = MaterialTheme.typography.titleLarge, modifier = Modifier.weight(1f))
            TextButton(onClick = { if (state.selected == null) onClose() else model.back() }) { Text("Zurück") }
        }
        state.error?.let { Text(it, color = MaterialTheme.colorScheme.error) }
        if (state.busy) LinearProgressIndicator(Modifier.fillMaxWidth())
        TextButton(onClick = { context.startActivity(Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:skydownent@gmail.com"))) }) { Text("Alternativ per E-Mail kontaktieren") }
        val selected = state.selected
        if (selected == null) {
            Text(if (mode == "queue") "Anfragen verwalten und gezielt zuweisen. Keine Einsicht in private Nutzerchats."
                else "Live-Unterstützung kann angefragt werden. Eine sofortige Antwort ist nicht garantiert.", style = MaterialTheme.typography.bodySmall)
            Row {
                TextButton(onClick = model::load, enabled = !state.busy) { Text("Aktualisieren") }
                if (mode == "listMine") TextButton(onClick = { composing = true }) { Text("Neue Anfrage") }
            }
            LazyColumn(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                if (state.loaded && state.items.isEmpty()) item { Text("Noch keine Anfragen in dieser Übersicht.") }
                items(state.items, key = { it.id }) { item ->
                    Surface(shape = MaterialTheme.shapes.medium, tonalElevation = 1.dp) {
                        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                            Text(item.title, style = MaterialTheme.typography.titleMedium)
                            Text(item.body)
                            Text(supportStatus(item.status), style = MaterialTheme.typography.labelMedium)
                            if (item.liveRequested) Text("Live-Unterstützung angefragt · noch keine Verbindungszusage", style = MaterialTheme.typography.bodySmall)
                            TextButton(onClick = { model.open(item) }, enabled = !state.busy) { Text("Unterhaltung öffnen") }
                            if (mode == "queue" && item.status != "closed") {
                                TextButton(onClick = { model.change("assign", item, uid) }, enabled = !state.busy) { Text("Mir zuweisen") }
                                OutlinedTextField(target, { target = it }, label = { Text("Supportkonto-ID") }, singleLine = true)
                                TextButton(onClick = { model.change("assign", item, target.trim()) }, enabled = !state.busy && target.isNotBlank()) { Text("Diesem Supportkonto zuweisen") }
                            }
                            if (mode != "listMine" && item.status == "assigned") TextButton(onClick = { model.change("take", item) }, enabled = !state.busy) { Text("Bearbeitung übernehmen") }
                            if (item.status != "closed") TextButton(onClick = { model.change("close", item) }, enabled = !state.busy) { Text("Anfrage schließen") }
                        }
                    }
                }
                item { Text("Letzte 30 Anfragen, manuell aktualisiert. Noch keine automatische Aktualisierung oder Push-Zusage.", style = MaterialTheme.typography.bodySmall) }
            }
        } else {
            Text(selected.title, style = MaterialTheme.typography.titleMedium)
            Text(selected.body)
            Text(when (state.status) {
                "in_progress" -> "Support hat übernommen. Nachrichten werden beim Aktualisieren geladen."
                "closed" -> "Anfrage geschlossen. Der Verlauf bleibt lesbar."
                else -> "Wartet auf Übernahme. Noch keine Live-Verbindung."
            }, style = MaterialTheme.typography.bodySmall)
            TextButton(onClick = { model.messages() }, enabled = !state.busy) { Text("Aktualisieren") }
            LazyColumn(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                if (state.cursor != null) item { TextButton(onClick = { model.messages(true) }, enabled = !state.busy) { Text("Ältere Nachrichten laden") } }
                items(state.messages, key = { it.id }) { DirectChatMessageBubble(it, "Gesprächspartner") }
            }
            if (state.canSend) Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedTextField(draft, { draft = it }, modifier = Modifier.weight(1f), label = { Text("Nachricht") }, maxLines = 5, isError = draft.length > 2000)
                TextButton(onClick = { val submitted = draft; model.send(submitted) { if (draft == submitted) draft = "" } },
                    enabled = !state.busy && draft.isNotBlank() && draft.length <= 2000) { Text("Senden") }
            }
        }
    }
    if (composing) AlertDialog(onDismissRequest = { if (!state.busy) composing = false }, title = { Text("Support anfragen") }, text = {
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            OutlinedTextField(title, { title = it }, label = { Text("Worum geht es?") })
            OutlinedTextField(body, { body = it }, label = { Text("Dein Anliegen") }, minLines = 3, maxLines = 6)
            Row { Checkbox(live, { live = it }); Text("Live-Unterstützung anfragen") }
            Text("Wartet auf Übernahme. Bitte keine Passwörter oder Zahlungsdaten senden.")
            state.error?.let { Text(it, color = MaterialTheme.colorScheme.error) }
        }
    }, confirmButton = { TextButton(onClick = { model.create(title, body, live) { composing = false; title = ""; body = "" } },
        enabled = !state.busy && title.isNotBlank() && title.length <= 120 && body.isNotBlank() && body.length <= 2000) { Text("Anfrage senden") } },
        dismissButton = { TextButton(onClick = { composing = false }, enabled = !state.busy) { Text("Abbrechen") } })
}

private fun supportStatus(status: String) = when (status) {
    "requested" -> "Eingegangen"; "assigned" -> "Zugewiesen"; "in_progress" -> "In Bearbeitung"
    "closed" -> "Geschlossen"; else -> "Status unbekannt"
}
