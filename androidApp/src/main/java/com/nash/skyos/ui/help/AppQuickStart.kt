package com.nash.skyos.ui.help

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.EnterTransition
import androidx.compose.animation.ExitTransition
import androidx.compose.animation.core.tween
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
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.HorizontalDivider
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
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.SkydownMotionTokens

/** Local optional guide, never a permission prompt or an AI request. */
@Composable
fun AppQuickStartEntry(title: String = "App kennenlernen") {
    var show by rememberSaveable { mutableStateOf(false) }
    TextButton(onClick = { show = true }, modifier = Modifier.heightIn(min = 48.dp)) { Text(title) }
    if (show) AppQuickStart { show = false }
}

@Composable
fun AppQuickStart(onClose: () -> Unit) {
    val focus = LocalFocusManager.current
    val reduceMotion = rememberSkydownReduceMotion()
    val entries = remember { AppFAQCatalog.quickStartIDs.mapNotNull { id -> AppFAQCatalog.entries.firstOrNull { it.id == id } } }
    var page by rememberSaveable { mutableIntStateOf(0) }
    var started by rememberSaveable { mutableStateOf(false) }
    var readingAll by rememberSaveable { mutableStateOf(false) }
    var showPractice by rememberSaveable { mutableStateOf(false) }
    var query by rememberSaveable { mutableStateOf("") }
    val readingPage = quickStartReadingPage(page, entries.size)
    val term = query.trim()
    val matchingIndices = entries.indices.filter { index ->
        val entry = entries[index]
        term.isEmpty() || (listOf(entry.question, entry.category) + entry.keywords).joinToString(" ").contains(term, ignoreCase = true)
    }
    Dialog(onDismissRequest = onClose, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(Modifier.fillMaxSize()) {
            Column(Modifier.safeDrawingPadding().padding(24.dp), verticalArrangement = Arrangement.spacedBy(20.dp)) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("Deine Welt. Dein Einstieg.", style = MaterialTheme.typography.titleMedium, modifier = Modifier.weight(1f))
                    TextButton(onClick = onClose) { Text("Schließen") }
                }
                if (!started && entries.isNotEmpty()) {
                    Column(Modifier.weight(1f).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(16.dp)) {
                        Text("Wie möchtest du starten?", style = MaterialTheme.typography.headlineLarge)
                        Text("Lass dir die App erklären oder probiere KI, Agent und Workflows mit Beispielen aus. Alles ist freiwillig.", style = MaterialTheme.typography.bodyLarge)
                        TextButton(onClick = { showPractice = !showPractice }, modifier = Modifier.fillMaxWidth()) {
                            Text(if (showPractice) "KI-Übung einklappen" else "KI-Übung ansehen")
                        }
                        if (showPractice) {
                            Text("6 kurze Schritte mit markierten Schaltflächen und eigenen Übungsfeldern. Es wird nichts gesendet oder ausgeführt.")
                            TourPracticePreview()
                            Text("Die interaktive Tour wechselt Ansichten. Sichere vorher ungesendete Texte und Anhänge.", style = MaterialTheme.typography.bodySmall)
                            Button(onClick = { onClose(); GuidedToolsTour.start() }, modifier = Modifier.fillMaxWidth()) { Text("KI, Agent & Workflows üben") }
                        }
                        HorizontalDivider()
                        Text("In Ruhe nachlesen", style = MaterialTheme.typography.titleMedium)
                        TextButton(onClick = { page = 0; readingAll = true; started = true }, modifier = Modifier.fillMaxWidth()) { Text("Alle Themen der Reihe nach lesen") }
                        Text("Oder wähle direkt, was dich interessiert:")
                        OutlinedTextField(value = query, onValueChange = { query = it.take(120) }, label = { Text("Thema suchen") }, singleLine = true,
                            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search), keyboardActions = KeyboardActions(onSearch = { focus.clearFocus() }), modifier = Modifier.fillMaxWidth())
                        if (query.isNotEmpty()) {
                            Text("${matchingIndices.size} passende Themen", style = MaterialTheme.typography.bodySmall)
                            TextButton(onClick = { query = "" }) { Text("Suche zurücksetzen") }
                        }
                        if (matchingIndices.isEmpty()) Text("Keine passenden Themen. Probiere zum Beispiel Chat, Musik oder Versand.")
                        matchingIndices.forEach { index ->
                            val entry = entries[index]
                            Surface(onClick = { focus.clearFocus(); page = index; readingAll = false; started = true }, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp),
                                shape = androidx.compose.foundation.shape.RoundedCornerShape(16.dp), tonalElevation = 2.dp) {
                                Row(Modifier.padding(12.dp), horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                                    TourTopicIcon(entry.id)
                                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                        Text(entry.category, style = MaterialTheme.typography.labelSmall)
                                        Text(entry.question)
                                    }
                                }
                            }
                        }
                    }
                } else if (entries.isNotEmpty()) {
                    TourReadingMode()
                    Text(if (readingAll) "${readingPage + 1} von ${entries.size} · ${entries[readingPage].category}" else entries[readingPage].category)
                    if (readingAll) LinearProgressIndicator(progress = { (readingPage + 1f) / entries.size }, modifier = Modifier.fillMaxWidth())
                    AnimatedContent(targetState = readingPage, transitionSpec = {
                        if (reduceMotion) EnterTransition.None togetherWith ExitTransition.None
                        else fadeIn(tween(SkydownMotionTokens.statusEnterDurationMillis)) togetherWith
                            fadeOut(tween(SkydownMotionTokens.statusEnterDurationMillis))
                    },
                        label = "Einstieg", modifier = Modifier.weight(1f)) { index ->
                        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(20.dp)) {
                            TourTopicIcon(entries[index].id)
                            Text(entries[index].question, style = MaterialTheme.typography.headlineLarge)
                            androidx.compose.foundation.text.selection.SelectionContainer {
                                Text(entries[index].answer, style = MaterialTheme.typography.bodyLarge)
                            }
                        }
                    }
                    Text("Optional, jederzeit erneut aufrufbar. Keine KI-Anfrage und kein Kauf durch diese Tour.", style = MaterialTheme.typography.bodySmall)
                    if (readingAll) {
                        TextButton(onClick = { started = false }) { Text("Alle Themen") }
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                            TextButton(onClick = { page = readingPage - 1 }, enabled = readingPage > 0) { Text("Zurück") }
                            Button(onClick = { if (readingPage == entries.lastIndex) started = false else page = readingPage + 1 }) {
                                Text(if (readingPage == entries.lastIndex) "Zur Themenauswahl" else "Nächstes Thema")
                            }
                        }
                    } else {
                        Button(onClick = { started = false }, modifier = Modifier.fillMaxWidth()) { Text("Zur Themenauswahl") }
                    }
                }
            }
        }
    }
}
