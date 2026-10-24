package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Box
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.draw.drawWithCache

/** Photographic stage contract aligned with SwiftUI. No timer, blur, shader or IO. */
internal object SkydownCinemaTokens {
    const val imageBreathingRoom = 72f
    const val accessibleBreathingRoom = 16f
    const val topInk = 0.24f
    const val middleInk = 0.64f
    const val bottomInk = 0.96f
    const val lightEdge = 0.12f
    const val arrivalLogoHeight = 160f
    const val accessibleLogoHeight = 96f
    const val arrivalTitleInset = 20f
}

@Composable
fun SkydownCinemaScrim(accent: Color, modifier: Modifier = Modifier) {
    Box(modifier.drawWithCache {
        val ink = Brush.verticalGradient(
            0f to Color.Black.copy(alpha = SkydownCinemaTokens.topInk),
            .38f to Color.Black.copy(alpha = SkydownCinemaTokens.middleInk),
            1f to Color.Black.copy(alpha = SkydownCinemaTokens.bottomInk), endY = size.height)
        val edge = Brush.linearGradient(
            listOf(accent.copy(alpha = SkydownCinemaTokens.lightEdge), Color.Transparent),
            start = Offset(size.width, 0f), end = Offset(0f, size.height))
        onDrawBehind { drawRect(ink); drawRect(edge) }
    })
}
