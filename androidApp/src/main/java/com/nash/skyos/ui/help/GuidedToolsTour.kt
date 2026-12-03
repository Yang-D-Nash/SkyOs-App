package com.nash.skyos.ui.help

import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableIntStateOf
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
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.material.icons.automirrored.filled.HelpOutline
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownLottieAccent
import com.nash.skyos.ui.component.SkydownLottieCue

/** UI only: no prompts, permissions, execution or persistence. */
object GuidedToolsTour {
    /** Phase 9: drei Übungen im einen KI-Chat (Fragen, Bilder, Aufgaben), danach der Abschluss (iOS gleich). */
    const val PRACTICE_STEPS = 3
    const val DONE_STEP = PRACTICE_STEPS
    var step by mutableIntStateOf(-1)
    var request by mutableIntStateOf(0)
    fun start() { step = 0; request++ }
    fun tapped(target: Int) { if (step == target) step++ }
}

/** SKYDOWN Deep: kantenlos – kein Kasten, Text liegt auf der Welt; Fortschritt als federnder Lichtstrich (iOS gleich). */
@Composable
fun GuidedToolsCoach() {
    val step = GuidedToolsTour.step
    val done = GuidedToolsTour.DONE_STEP
    val instructions = listOf(
        "Schreib einfach, was du wissen willst. Der Chip über dem Feld zeigt, was die KI daraus macht.",
        "Beginne mit „Mach ein Bild von …“. Der Chip wechselt dann auf „Bild erstellen“.",
        "Schreib „Erinnere mich …“ oder „Neue Aufgabe …“. Im echten Chat öffnet sich dann der Agent.",
        "Alles läuft in einem Chat. Automationen findest du unter „Ideen zum Start“, sobald der Chat leer ist.",
    )
    val titles = listOf("Fragen", "Bilder", "Aufgaben", "Tour abgeschlossen")
    val haptics = LocalHapticFeedback.current
    val accent = MaterialTheme.colorScheme.primary
    val muted = MaterialTheme.colorScheme.onSurfaceVariant
    fun go(to: Int) { haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove); GuidedToolsTour.step = to }
    if (step in instructions.indices) {
        Column(Modifier.fillMaxWidth().testTag("tour.coach"), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Row(horizontalArrangement = Arrangement.spacedBy(10.dp), verticalAlignment = Alignment.CenterVertically) {
                key(GuidedToolsTour.request, step) {
                    SkydownLottieAccent(if (step == GuidedToolsTour.DONE_STEP) SkydownLottieCue.Confirmation else SkydownLottieCue.Guidance,
                        accent, Modifier.size(24.dp))
                }
                Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                    Text(if (step == done) "APP-TOUR" else "APP-TOUR · ${step + 1} VON $done", style = MaterialTheme.typography.labelSmall,
                        color = muted, maxLines = 1)
                    Text(titles[step], style = MaterialTheme.typography.titleMedium, maxLines = 1, overflow = TextOverflow.Ellipsis,
                        modifier = Modifier.semantics { heading() })
                }
                IconButton(onClick = { go(-1) }) { Icon(Icons.Default.Close, contentDescription = "Tour beenden", tint = muted) }
            }
            TourProgressLine(minOf(step + 1, done) / done.toFloat())
            Text(instructions[step], style = MaterialTheme.typography.bodyMedium)
            Text("Nur eine Übung – nichts wird gesendet oder ausgeführt.", style = MaterialTheme.typography.bodySmall, color = muted, maxLines = 1)
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                if (step > 0) IconButton(onClick = { go(step - 1) }) {
                    Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Vorherige Übung", tint = accent)
                }
                Spacer(Modifier.weight(1f))
                BrandActionButton(text = if (step < done) "Überspringen" else "Fertig", onClick = { go(if (step < done) step + 1 else -1) },
                    accent = accent, filled = step == done, compact = true, maxLines = 1)
            }
        }
    } else {
        BrandActionButton(text = "Den KI-Chat üben", onClick = { GuidedToolsTour.start() }, accent = accent,
            icon = Icons.AutoMirrored.Filled.HelpOutline, filled = false, compact = true, maxLines = 1,
            modifier = Modifier.testTag("tour.start"))
    }
}

@Composable
fun Modifier.guidedToolsTarget(step: Int): Modifier = border(
    3.dp, if (GuidedToolsTour.step == step) MaterialTheme.colorScheme.primary else Color.Transparent,
    RoundedCornerShape(12.dp),
)
