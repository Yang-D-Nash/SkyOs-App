package com.nash.skyos.ui.theme

import android.content.res.Configuration
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp

/**
 * Design-time sheet of every Skydown text style (debug source set only, iOS twin: `TypographyPreview.swift`).
 * Deliberately shows all display faces at once; real screens use at most two.
 */
@Composable
fun TypographyPreview() {
    val type = MaterialTheme.typography
    val styles: List<Pair<String, TextStyle>> = listOf(
        "displayLarge · Sedgwick" to type.displayLarge,
        "displayMedium · Sedgwick" to type.displayMedium,
        "displaySmall · Sedgwick" to type.displaySmall,
        "headlineLarge · Sedgwick" to type.headlineLarge,
        "headlineMedium · Caveat Brush" to type.headlineMedium,
        "headlineSmall · Caveat Brush" to type.headlineSmall,
        "titleLarge · Caveat Brush" to type.titleLarge,
        "titleMedium · Inter" to type.titleMedium,
        "titleSmall · Inter" to type.titleSmall,
        "bodyLarge · Inter" to type.bodyLarge,
        "bodyMedium · Inter" to type.bodyMedium,
        "bodySmall · Inter" to type.bodySmall,
        "labelLarge · Inter" to type.labelLarge,
        "labelMedium · Inter" to type.labelMedium,
        "labelSmall · Inter" to type.labelSmall,
        "AppTextStyles.spray · Rubik Spray Paint" to AppTextStyles.spray,
        "AppTextStyles.marker · Permanent Marker" to AppTextStyles.marker,
    )
    Column(
        Modifier
            .background(MaterialTheme.colorScheme.background)
            .verticalScroll(rememberScrollState())
            .padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(18.dp),
    ) {
        styles.forEach { (label, style) ->
            Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text(label, style = type.labelMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
                Text("SKYDOWN", style = style, color = MaterialTheme.colorScheme.onBackground)
                Text("Wenn der Himmel fällt, beginnt ein neuer Horizont.", style = style,
                    color = MaterialTheme.colorScheme.onBackground)
            }
        }
    }
}

@Preview(name = "Light · 1.0", showBackground = true, fontScale = 1f, heightDp = 2600)
@Preview(name = "Light · 2.0", showBackground = true, fontScale = 2f, heightDp = 4800)
@Preview(name = "Dark · 1.0", showBackground = true, fontScale = 1f, heightDp = 2600,
    uiMode = Configuration.UI_MODE_NIGHT_YES or Configuration.UI_MODE_TYPE_NORMAL)
@Preview(name = "Dark · 2.0", showBackground = true, fontScale = 2f, heightDp = 4800,
    uiMode = Configuration.UI_MODE_NIGHT_YES or Configuration.UI_MODE_TYPE_NORMAL)
@Composable
private fun TypographyPreviewMatrix() {
    SkydownTheme { TypographyPreview() }
}
