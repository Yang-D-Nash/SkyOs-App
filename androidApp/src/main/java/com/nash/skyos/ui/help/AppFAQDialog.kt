package com.nash.skyos.ui.help

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties

@Composable
fun AppFAQDialog(onDismiss: () -> Unit) {
    var query by rememberSaveable { mutableStateOf("") }
    var expanded by rememberSaveable { mutableStateOf<String?>(null) }
    val results = remember(query) { AppFAQCatalog.entries.filter { it.matches(query) } }
    val context = LocalContext.current
    var feedback by remember { mutableStateOf<String?>(null) }
    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(Modifier.fillMaxSize()) {
            Column(Modifier.safeDrawingPadding().padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("FAQ-Helfer", style = MaterialTheme.typography.headlineSmall, modifier = Modifier.weight(1f))
                    TextButton(onClick = onDismiss) { Text("Schließen") }
                }
                Text("App-Hilfe ohne KI-Verbrauch. Deine Suche bleibt auf dem Gerät; keine Einsicht in persönliche Kontodaten.",
                    style = MaterialTheme.typography.bodySmall)
                AppQuickStartEntry()
                OutlinedTextField(value = query, onValueChange = { query = it }, label = { Text("Frage oder Stichwort") }, modifier = Modifier.fillMaxWidth())
                LazyColumn(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    if (results.isEmpty()) item { Text("Keine passende Hilfe gefunden. Versuche Chat, Abo, Erinnerung oder Bestellung.") }
                    items(results, key = { it.id }) { entry ->
                        Column {
                            TextButton(onClick = { expanded = if (expanded == entry.id) null else entry.id }, modifier = Modifier.fillMaxWidth()) {
                                Column(Modifier.weight(1f)) {
                                    Text(entry.category, style = MaterialTheme.typography.labelSmall)
                                    Text(entry.question, style = MaterialTheme.typography.titleMedium)
                                }
                                Text(if (expanded == entry.id) "−" else "+")
                            }
                            if (expanded == entry.id) {
                                SelectionContainer { Text(entry.answer, modifier = Modifier.padding(horizontal = 12.dp)) }
                                TextButton(onClick = {
                                    val text = entry.question + "\n\n" + entry.answer + "\n\nSkydown App-Hilfe · Stand " + AppFAQCatalog.version
                                    try {
                                        val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text)
                                        context.startActivity(Intent.createChooser(send, "Antwort teilen"))
                                    } catch (_: android.content.ActivityNotFoundException) { feedback = "Teilen ist auf diesem Gerät nicht verfügbar." }
                                }) { Text("Antwort teilen") }
                            }
                            HorizontalDivider()
                        }
                    }
                    item {
                        TextButton(onClick = {
                            try { context.startActivity(Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:skydownent@gmail.com"))) }
                            catch (_: android.content.ActivityNotFoundException) { feedback = "Kein Mailprogramm verfügbar. Kontakt: skydownent@gmail.com" }
                        }) { Text("Support per E-Mail") }
                        if (feedback != null) Text(feedback!!)
                        Text("Wissensstand ${AppFAQCatalog.version}. Keine Zahlungs-, Bestell- oder Rechtsbestätigung.", style = MaterialTheme.typography.bodySmall)
                    }
                }
            }
        }
    }
}
