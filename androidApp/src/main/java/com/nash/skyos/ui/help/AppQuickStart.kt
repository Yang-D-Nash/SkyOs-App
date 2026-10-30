package com.nash.skyos.ui.help

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties

/** Local optional guide, never a permission prompt or an AI request. */
@Composable
fun AppQuickStartEntry() {
    var show by rememberSaveable { mutableStateOf(false) }
    TextButton(onClick = { show = true }, modifier = Modifier.heightIn(min = 48.dp)) { Text("App kennenlernen") }
    if (show) AppQuickStart { show = false }
}

@Composable
private fun AppQuickStart(onClose: () -> Unit) {
    val entries = remember { AppFAQCatalog.quickStartIDs.mapNotNull { id -> AppFAQCatalog.entries.firstOrNull { it.id == id } } }
    var page by rememberSaveable { mutableIntStateOf(0) }
    Dialog(onDismissRequest = onClose, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(Modifier.fillMaxSize()) {
            Column(Modifier.safeDrawingPadding().padding(24.dp), verticalArrangement = Arrangement.spacedBy(20.dp)) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("Deine Welt. Dein Einstieg.", style = MaterialTheme.typography.titleMedium, modifier = Modifier.weight(1f))
                    TextButton(onClick = onClose) { Text("Schließen") }
                }
                if (entries.isNotEmpty()) {
                    Text("${page + 1} von ${entries.size} · ${entries[page].category}")
                    LinearProgressIndicator(progress = { (page + 1f) / entries.size }, modifier = Modifier.fillMaxWidth())
                    AnimatedContent(targetState = page, transitionSpec = { fadeIn() togetherWith fadeOut() },
                        label = "Einstieg", modifier = Modifier.weight(1f)) { index ->
                        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(20.dp)) {
                            Text(entries[index].question, style = MaterialTheme.typography.headlineLarge)
                            Text(entries[index].answer, style = MaterialTheme.typography.bodyLarge)
                        }
                    }
                    Text("Optional, jederzeit erneut aufrufbar. Keine KI-Anfrage und kein Kauf durch diese Tour.", style = MaterialTheme.typography.bodySmall)
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                        TextButton(onClick = { page-- }, enabled = page > 0) { Text("Zurück") }
                        Button(onClick = { if (page == entries.lastIndex) onClose() else page++ }) {
                            Text(if (page == entries.lastIndex) "Fertig" else "Weiter")
                        }
                    }
                }
            }
        }
    }
}
