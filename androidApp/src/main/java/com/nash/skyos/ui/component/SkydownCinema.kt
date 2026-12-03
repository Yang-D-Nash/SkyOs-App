package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.draw.drawWithCache
import androidx.compose.foundation.Canvas
import androidx.compose.ui.unit.dp
import androidx.compose.ui.semantics.clearAndSetSemantics
import com.nash.skyos.ui.theme.skydownIsDarkPalette

/** Photographic stage contract aligned with SwiftUI. No timer, blur, shader or IO. */
internal object SkydownCinemaTokens {
    const val imageBreathingRoom = 72f
    const val accessibleBreathingRoom = 16f
    const val topInk = 0.24f
    const val middleInk = 0.64f
    const val bottomInk = 0.96f
    const val lightEdge = 0.12f
    const val openingMinHeight = 440f
    const val openingAccessibleMinHeight = 320f
    const val openingImageRoom = 112f
    const val openingAccessibleImageRoom = 64f
    const val editorialTitleSize = 46f
    const val worldPhotoHeight = 320f
    /** Welt-Hero: größer und kinoreif wie Home (gleiche Werte wie iOS). */
    const val heroPhotoHeight = 460f
    const val heroPhotoAccessibleHeight = 240f
    const val heroImageRoom = 210f
    const val heroAccessibleImageRoom = 120f
    const val heroTitleSize = 56f
    const val worldPhotoAccessibleHeight = 180f
    const val photoTopFull = 0.18f
    const val photoFadeStart = 0.44f
    const val photoBottomClear = 0.72f
    const val photoSideFull = 0.01f
    const val photoInk = 0.10f
    const val photoWorldLight = 0.06f
    const val photoVerticalAnchor = 0.38f
    const val worldStagePadding = 24f
    const val worldStageSpacing = 16f
    const val worldLogoWidth = 68f
    const val worldLogoHeight = 80f
    // SKYDOWN Deep launch: the skyline mark is the hero of the arrival.
    const val openingMarkWidth = 300f
    const val openingMarkHeight = 354f
    const val releasePhotoAnchor = 0.44f
    const val releasePhotoFadeStart = 0.54f
    const val releasePhotoBottomClear = 0.82f
    const val releasePhotoSideFull = 0.04f
    const val artistPhotoAnchor = 0.30f
    const val artistPhotoFadeStart = 0.34f
    const val artistPhotoBottomClear = 0.55f
    const val artistPhotoSideFull = 0.06f
    // Artist page portrait: taller stage, identity starts only after the photo has nearly dissolved.
    const val portraitPhotoHeight = 560f
    const val portraitPhotoAccessibleHeight = 260f
    const val portraitReadingTop = 470f
    const val portraitAccessibleReadingTop = 230f
    const val portraitPhotoAnchor = 0.28f
    const val portraitPhotoFadeStart = 0.58f
    const val portraitPhotoBottomClear = 0.92f
    const val portraitPhotoSideFull = 0.01f
    const val filmPhotoAnchor = 0.50f
    const val filmPhotoFadeStart = 0.58f
    const val filmPhotoBottomClear = 0.82f
    const val filmPhotoSideFull = 0.01f
    const val horizonLength = 64f
    const val horizonHeight = 12f
}

/** Decorative light seam, not progress or a control. No animation or IO. */
@Composable
@Suppress("UNUSED_PARAMETER")
fun SkydownCinemaHorizon(world: SkydownAtmosphereWorld = SkydownAtmosphereWorld.Home, onDarkPhotograph: Boolean = false,
    centered: Boolean = false) {
    // One neutral hairline like the rule under a film credit; the room light already carries the world colour.
    val colors = androidx.compose.material3.MaterialTheme.colorScheme
    val ink = if (onDarkPhotograph) Color.White else colors.onSurface
    Canvas(Modifier.fillMaxWidth().height(SkydownCinemaTokens.horizonHeight.dp).clearAndSetSemantics {}) {
        val y = size.height / 2
        val stroke = 1.dp.toPx()
        if (centered) {
            drawLine(Brush.horizontalGradient(listOf(Color.Transparent, ink.copy(alpha = .55f), Color.Transparent)),
                Offset(0f, y), Offset(size.width, y), stroke)
        } else {
            val end = minOf(size.width, SkydownCinemaTokens.horizonLength.dp.toPx())
            drawLine(ink.copy(alpha = .55f), Offset(0f, y), Offset(end, y), stroke)
            if (size.width > end) drawLine(Brush.horizontalGradient(listOf(ink.copy(alpha = .14f), Color.Transparent),
                startX = end, endX = size.width), Offset(end, y), Offset(size.width, y), stroke)
        }
    }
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
