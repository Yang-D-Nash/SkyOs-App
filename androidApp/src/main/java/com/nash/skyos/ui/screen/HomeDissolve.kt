package com.nash.skyos.ui.screen

import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.CompositingStrategy
import androidx.compose.ui.graphics.graphicsLayer

/** Keine Kante: das Foto löst sich nach unten in den gemeinsamen Hintergrund auf (wie iOS `dissolveMask`). */
internal fun Modifier.homeDissolve(): Modifier = this
    .graphicsLayer { compositingStrategy = CompositingStrategy.Offscreen }
    .drawWithContent {
        drawContent()
        drawRect(Brush.verticalGradient(HomeOpeningSceneTokens.dissolveStart to Color.Black, 1f to Color.Transparent),
            blendMode = BlendMode.DstIn)
    }
