package com.nash.skyos.ui.component

import com.nash.skyos.R
import androidx.compose.ui.res.stringResource
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp

/**
 * Kurzanleitung beim ersten Öffnen (Owner 04.12.: „Sinn geben … so einfach wie möglich“). Drei Schritte, ein
 * Beispiel zum Ausprobieren, danach weg; über das Fragezeichen jederzeit wieder da. iOS: `SongwritingCoWriterGuide`.
 */
internal object SongwritingCoWriterGuideContent {
    const val titleRes = R.string.ai_songwriting_co_writer_how_it_works
    val steps = listOf(
        "Wähl, was du brauchst" to "Reime, Hook, Strophe, Punchline oder ehrliches Feedback.",
        "Gib deine Idee ein" to "Ein Wort, eine Zeile oder ein Gedanke. Fotos, Sprachmemos und Notizen gehen auch.",
        "Nimm, was passt" to "Du bist der Autor. Mit „In meinem Stil“ lernt der Co-Writer, wie du schreibst.",
    )
    const val exampleTitle = "Mit Beispiel starten"
    const val dismissTitle = "Verstanden"
    /** Beispiel: Reime auf „Nacht“ – das schnellste Ergebnis, um zu sehen, was passiert. */
    const val exampleInput = "Nacht"
}

@Composable
internal fun SongwritingCoWriterGuide(onTryExample: () -> Unit, onDismiss: () -> Unit) {
    val colors = MaterialTheme.colorScheme
    Column(
        Modifier.fillMaxWidth()
            .background(colors.surfaceVariant.copy(alpha = 0.8f), RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
            .padding(16.dp)
            .testTag("ai.cowriter.guide"),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Text(stringResource(SongwritingCoWriterGuideContent.titleRes), style = MaterialTheme.typography.titleMedium, color = colors.onSurface)
        SongwritingCoWriterGuideContent.steps.forEachIndexed { index, (title, detail) ->
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp),
                modifier = Modifier.semantics(mergeDescendants = true) {}) {
                Box(Modifier.size(28.dp).background(colors.primary.copy(alpha = 0.18f), CircleShape).clearAndSetSemantics { },
                    contentAlignment = Alignment.Center) {
                    Text("${index + 1}", style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.Bold),
                        color = colors.onSurface)
                }
                Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                    Text(title, style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.SemiBold),
                        color = colors.onSurface)
                    Text(detail, style = MaterialTheme.typography.bodySmall, color = colors.onSurfaceVariant)
                }
            }
        }
        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
            TextButton(onClick = onTryExample, modifier = Modifier.testTag("ai.cowriter.guide.example")) {
                Text(SongwritingCoWriterGuideContent.exampleTitle, fontWeight = FontWeight.SemiBold, color = colors.primary)
            }
            Spacer(Modifier.weight(1f))
            TextButton(onClick = onDismiss) {
                Text(SongwritingCoWriterGuideContent.dismissTitle, color = colors.onSurfaceVariant)
            }
        }
    }
}
