package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.unit.dp

/**
 * SKYDOWN Deep arrival atmosphere: one quiet, deep light behind the skyline mark. Clean, no rays or fog.
 * Decorative and finite: follows the stage's one-time [settle] (0→1), never loops, never takes input.
 */
@Composable
fun SkydownOpeningAtmosphere(settle: Float, modifier: Modifier = Modifier) {
    val w = SkydownCinemaTokens.openingMarkWidth
    val h = SkydownCinemaTokens.openingMarkHeight
    // Kino-Titel: a neutral, cold projector light; no brand colour wash behind the mark.
    val light = Color(0xFFC9D8E6).copy(alpha = 0.12f * settle)
    // The light fades out well inside its box, so no edge of the box is ever visible.
    Box(modifier.size((w * 1.6f).dp, (h * 1.4f).dp).clearAndSetSemantics {}.drawBehind {
        drawRect(Brush.radialGradient(listOf(light, Color.Transparent), radius = size.minDimension / 2f * 0.94f))
    })
}
