package com.nash.skyos.ui.help

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.component.SkydownPremiumTextField

/** Exercise state only: never delegates to real drafts, payments or automation. */
@Composable
fun GuidedToolsPractice() {
    val goals = remember { mutableStateMapOf<Int, String>() }
    val details = remember { mutableStateMapOf<Int, String>() }
    val step = GuidedToolsTour.step
    val focus = LocalFocusManager.current
    val scroll = rememberScrollState()
    LaunchedEffect(step) { scroll.scrollTo(0) }
    val titles = listOf("KI-Frage", "Agent-Auftrag", "Workflow-Entwurf")
    val goalLabels = listOf("1 · Deine Frage", "1 · Dein Ziel", "1 · Name des Workflows")
    val detailLabels = listOf("2 · Antwortformat", "2 · Grenzen und Rückfragen", "2 · Schritte, eine Zeile pro Schritt")
    val examples = listOf(
        "Hilf mir, meinen neuen Song anzukündigen." to "Drei kurze Captions. Kein Datum oder Namen erfinden.",
        "Plane die Vorbereitung meines Musikvideos." to "Frage nach Budget und Zeitrahmen. Keine externen Aktionen ausführen.",
        "Release vorbereiten" to "Ideen als Notiz sammeln\nDrehplan prüfen\nVeröffentlichung manuell freigeben",
    )
    if (step in 3..5) {
        val index = step - 3
        val goal = goals[step].orEmpty()
        val detail = details[step].orEmpty()
        val valid = goal.isNotBlank() && detail.isNotBlank() && (step != 5 || detail.lines().count { it.isNotBlank() } >= 2)
        Column(Modifier.fillMaxWidth().verticalScroll(scroll).padding(16.dp), verticalArrangement = Arrangement.spacedBy(16.dp)) {
            Text("Übungsmodus · ${titles[index]}", style = MaterialTheme.typography.headlineSmall)
            Text("Keine echten Entwürfe. Diese Angaben werden beim Beenden verworfen. Bitte keine vertraulichen Daten eingeben.")
            SkydownPremiumTextField(value = goal, onValueChange = { goals[step] = it.take(1500) },
                modifier = Modifier.fillMaxWidth().guidedToolsTarget(step).testTag("tour.practice.goal"),
                label = goalLabels[index], singleLine = false, maxLines = 4)
            SkydownPremiumTextField(value = detail, onValueChange = { details[step] = it.take(1500) },
                modifier = Modifier.fillMaxWidth().guidedToolsTarget(step).testTag("tour.practice.details"),
                label = detailLabels[index], singleLine = false, minLines = 3, maxLines = 5)
            TextButton(onClick = {
                if (goal.isBlank()) goals[step] = examples[index].first
                if (detail.isBlank()) details[step] = examples[index].second
            }) { Text("Leere Felder mit Beispiel füllen") }
            Text(when {
                goal.isBlank() -> "Fülle zuerst das erste Feld aus oder nutze das Beispiel."
                detail.isBlank() -> "Ergänze jetzt das zweite Feld."
                !valid -> "Schreibe mindestens zwei Schritte in getrennte Zeilen."
                else -> "Alles ausgefüllt. Du kannst jetzt weitergehen – es wird nichts gesendet."
            })
            Button(onClick = { focus.clearFocus(); GuidedToolsTour.tapped(step) }, enabled = valid) {
                Text(when (step) { 3 -> "Weiter zur Agent-Übung"; 4 -> "Weiter zur Workflow-Übung"; else -> "Übung abschließen" })
            }
        }
    } else Text(if (step == 6) "Übung abgeschlossen. Erst nach „Fertig“ kehrst du zu den normalen Funktionen zurück. Dort gelten die tatsächlichen Freigaben und Kontingente."
        else "Tippe zunächst auf den markierten Einstieg. Danach übst du die Eingaben ohne Senden oder Ausführen.", modifier = Modifier.padding(16.dp))
}
