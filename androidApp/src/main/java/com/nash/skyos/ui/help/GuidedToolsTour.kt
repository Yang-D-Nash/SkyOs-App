package com.nash.skyos.ui.help

import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.key
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.ui.Alignment
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.component.SkydownLottieAccent
import com.nash.skyos.ui.component.SkydownLottieCue

/** UI only: no prompts, permissions, execution or persistence. */
object GuidedToolsTour {
    var step by mutableIntStateOf(-1)
    var request by mutableIntStateOf(0)
    fun start() { step = 0; request++ }
    fun tapped(target: Int) { if (step == target) step++ }
}

@Composable
fun GuidedToolsCoach() {
    val step = GuidedToolsTour.step
    val instructions = listOf(
        "Tippe auf das umrandete Core AI. Hier stellst du Fragen.",
        "Tippe auf den umrandeten Agent. Hier planst du Aufgaben mit mehreren Schritten.",
        "Tippe auf den umrandeten Workflow-Einstieg. Hier organisierst du Abläufe.",
        "Fülle Frage und Antwortformat aus. Du kannst auch ein Beispiel einsetzen.",
        "Beschreibe dein Ziel und was der Agent beachten soll.",
        "Gib dem Ablauf einen Namen. Schreibe mindestens zwei Schritte untereinander.",
        "Es wurde nichts gesendet oder ausgeführt. Deine Übungsdaten werden beim Verlassen verworfen.",
    )
    val titles = listOf("KI entdecken", "Agent entdecken", "Workflows entdecken", "KI ausprobieren", "Agent ausprobieren", "Workflow ausprobieren", "Tour abgeschlossen")
    val scroll = rememberScrollState()
    LaunchedEffect(step) { scroll.scrollTo(0) }
    if (step in instructions.indices) Surface(shape = RoundedCornerShape(16.dp), tonalElevation = 3.dp) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                key(GuidedToolsTour.request, step) {
                    SkydownLottieAccent(if (step == 6) SkydownLottieCue.Confirmation else SkydownLottieCue.Guidance,
                        MaterialTheme.colorScheme.primary, Modifier.size(24.dp))
                }
                Text(if (step == 6) titles[6] else "${step + 1}/6 · ${titles[step]}", modifier = Modifier.weight(1f), style = MaterialTheme.typography.titleMedium)
                IconButton(onClick = { GuidedToolsTour.step = -1 }) { Icon(Icons.Default.Close, contentDescription = "Tour beenden") }
            }
            LinearProgressIndicator(progress = { minOf(step + 1, 6) / 6f }, modifier = Modifier.fillMaxWidth())
            Column(Modifier.heightIn(max = 84.dp).verticalScroll(scroll), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text(instructions[step])
                Text(if (step < 3) "Gesperrt? Überspringen ist möglich und schaltet nichts frei." else "Nur eine Übung – kein Senden und keine Ausführung.", style = MaterialTheme.typography.bodySmall)
            }
            Row(verticalAlignment = Alignment.CenterVertically) {
                if (step in 4..6) IconButton(onClick = { GuidedToolsTour.step-- }) {
                    Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Vorherige Übung")
                }
                Spacer(Modifier.weight(1f))
                if (step < 6) TextButton(onClick = { GuidedToolsTour.step++ }) { Text("Überspringen") }
                else TextButton(onClick = { GuidedToolsTour.step = -1 }) { Text("Fertig") }
            }
        }
    } else {
        TextButton(onClick = { GuidedToolsTour.start() }, modifier = Modifier.heightIn(min = 48.dp)) { Text("Tour & Eingaben üben") }
    }
}

@Composable
fun Modifier.guidedToolsTarget(step: Int): Modifier = border(
    3.dp, if (GuidedToolsTour.step == step) MaterialTheme.colorScheme.primary else Color.Transparent,
    RoundedCornerShape(12.dp),
)
