package com.nash.skyos.ui.help

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.filled.Check
import androidx.compose.ui.text.style.TextOverflow
import com.nash.skyos.ui.component.BrandActionButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.component.AiIntentChip
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.model.AiChatIntent
import com.nash.skyos.ui.model.AiIntentRouter
import com.nash.skyos.ui.component.rememberSkydownReduceMotion

/**
 * Exercise state only: never delegates to real drafts, payments or automation.
 * Phase 9: übt den einen KI-Chat – der echte Absichts-Router zeigt live den Chip, gesendet wird nichts (iOS gleich).
 */
@Composable
fun GuidedToolsPractice() {
    val drafts = remember { mutableStateMapOf<Int, String>() }
    val step = GuidedToolsTour.step
    val focus = LocalFocusManager.current
    val scroll = rememberScrollState()
    val reduceMotion = rememberSkydownReduceMotion()
    LaunchedEffect(step) { scroll.scrollTo(0) }
    val titles = listOf("Eine Frage stellen", "Ein Bild erstellen", "Eine Aufgabe anlegen")
    val examples = listOf(
        "Schreib drei kurze Captions für meinen neuen Song.",
        "Mach ein Bild von einem Konzertsaal im Nebel",
        "Erinnere mich morgen an den Release",
    )
    val mismatchHints = listOf(
        "Das klingt nach einem anderen Weg. Für diese Übung reicht eine einfache Frage.",
        "Beginne mit „Mach ein Bild von“, dann erkennt die KI ein Bild.",
        "Beginne mit „Erinnere mich“ oder „Neue Aufgabe“, dann übernimmt der Agent.",
    )
    val nextTitles = listOf("Weiter zu Bildern", "Weiter zu Aufgaben", "Übung abschließen")
    if (step in 0 until GuidedToolsTour.PRACTICE_STEPS) {
        val draft = drafts[step].orEmpty()
        val intent = AiIntentRouter.intent(draft, allowsAgent = true)
        val matches = draft.isNotBlank() && when (step) {
            0 -> intent == AiChatIntent.Text
            1 -> intent == AiChatIntent.Image
            else -> intent is AiChatIntent.Agent
        }
        Column(Modifier.fillMaxWidth().verticalScroll(scroll).padding(16.dp), verticalArrangement = Arrangement.spacedBy(16.dp)) {
            Text(titles[step], style = MaterialTheme.typography.headlineSmall, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Text("Übungsfeld – wird beim Beenden verworfen. Bitte keine vertraulichen Daten eingeben.",
                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            val springIn = spring<Float>(dampingRatio = 0.82f, stiffness = Spring.StiffnessMediumLow)
            AnimatedVisibility(
                visible = draft.isNotBlank(),
                enter = if (reduceMotion) fadeIn() else scaleIn(springIn, initialScale = 0.86f) + fadeIn(),
                exit = if (reduceMotion) fadeOut() else scaleOut(springIn, targetScale = 0.86f) + fadeOut(),
            ) { AiIntentChip(intent = intent, onRevertToText = {}) }
            SkydownPremiumTextField(value = draft, onValueChange = { drafts[step] = it.take(1500) },
                modifier = Modifier.fillMaxWidth().guidedToolsTarget(step).testTag("tour.practice.goal"),
                label = "Deine Nachricht", singleLine = false, minLines = 3, maxLines = 5)
            if (draft.isBlank()) BrandActionButton(text = "Beispiel einsetzen", onClick = { drafts[step] = examples[step] },
                accent = MaterialTheme.colorScheme.primary, filled = false, compact = true, maxLines = 1)
            Text(when {
                draft.isBlank() -> "Schreib etwas oder setze das Beispiel ein."
                matches -> "Erkannt. Im echten Chat würde das jetzt diesen Weg nehmen – hier wird nichts gesendet."
                else -> mismatchHints[step]
            }, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            BrandActionButton(text = nextTitles[step], onClick = { focus.clearFocus(); GuidedToolsTour.tapped(step) },
                accent = MaterialTheme.colorScheme.primary, enabled = matches, maxLines = 1,
                icon = if (step == 2) Icons.Default.Check else Icons.AutoMirrored.Filled.ArrowForward,
                modifier = Modifier.fillMaxWidth().testTag("tour.practice.next"))
        }
    } else if (step == GuidedToolsTour.DONE_STEP) {
        Text("Übung abgeschlossen. Nach „Fertig“ bist du zurück im Chat. Dort gelten die tatsächlichen Freigaben und Kontingente.",
            style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.padding(16.dp))
    }
}
