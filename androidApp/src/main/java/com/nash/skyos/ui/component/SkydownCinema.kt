package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Box
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.draw.drawWithCache
import androidx.compose.foundation.Canvas
import androidx.compose.ui.unit.dp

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
fun SkydownCinemaFrame(accent: Color, modifier: Modifier = Modifier) {
    Canvas(modifier) {
        val inset = 14.dp.toPx()
        val arm = 24.dp.toPx()
        val right = size.width - inset
        val tint = accent.copy(alpha = .55f)
        val stroke = 1.dp.toPx()
        drawLine(tint, Offset(inset, inset + arm), Offset(inset, inset), stroke)
        drawLine(tint, Offset(inset, inset), Offset(inset + arm, inset), stroke)
        drawLine(tint, Offset(right - arm, inset), Offset(right, inset), stroke)
        drawLine(tint, Offset(right, inset), Offset(right, inset + arm), stroke)
    }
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
