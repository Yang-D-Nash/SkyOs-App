package com.nash.skyos.ui.component

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.composed
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.boundsInWindow
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalWindowInfo
import androidx.compose.ui.unit.dp

/**
 * Lebendig-Schicht: Karten setzen sich beim Scrollen sanft am Bildschirmrand ab und steigen beim Eintreten auf.
 * Gleiche Werte wie iOS `SkydownLiveScroll.swift`. Die Position wird nur in der Zeichenebene gelesen
 * (`graphicsLayer`), also keine Recomposition beim Scrollen; keine Schleife, kein IO.
 */
object SkydownLiveScrollTokens {
    val edgeZone = 120.dp
    const val scaleDepth = 0.04f
    const val fadeDepth = 0.35f
    val rise = 10.dp

    /** 0 = voll sichtbar, 1 = ganz in der Randzone. Flächen über den ganzen Bildschirm bleiben bei 0. */
    fun edgeFraction(top: Float, bottom: Float, viewportHeight: Float, zone: Float): Pair<Float, Float> {
        if (viewportHeight <= zone * 2f) return 0f to 0f
        val entering = ((top - (viewportHeight - zone)) / zone).coerceIn(0f, 1f)
        val leaving = ((zone - bottom) / zone).coerceIn(0f, 1f)
        return entering to leaving
    }
}

/** Sanftes Ein- und Ausklingen am Scroll-Rand; bei „Bewegung reduzieren“ ohne Wirkung. */
fun Modifier.skydownScrollSettle(): Modifier = composed {
    if (rememberSkydownReduceMotion()) return@composed Modifier
    val viewportHeight = LocalWindowInfo.current.containerSize.height.toFloat()
    val density = LocalDensity.current
    val zone = with(density) { SkydownLiveScrollTokens.edgeZone.toPx() }
    val rise = with(density) { SkydownLiveScrollTokens.rise.toPx() }
    var entering by remember { mutableFloatStateOf(0f) }
    var leaving by remember { mutableFloatStateOf(0f) }
    Modifier
        .onGloballyPositioned { coordinates ->
            if (!coordinates.isAttached) return@onGloballyPositioned
            val bounds = coordinates.boundsInWindow()
            // boundsInWindow ist auf das Fenster beschnitten; die volle Höhe kommt aus size.
            val top = if (bounds.top <= 0f) bounds.bottom - coordinates.size.height else bounds.top
            val (enter, leave) = SkydownLiveScrollTokens.edgeFraction(
                top, top + coordinates.size.height, viewportHeight, zone)
            entering = enter
            leaving = leave
        }
        .graphicsLayer {
            val t = maxOf(entering, leaving)
            val scale = 1f - SkydownLiveScrollTokens.scaleDepth * t
            scaleX = scale
            scaleY = scale
            alpha = 1f - SkydownLiveScrollTokens.fadeDepth * t
            translationY = rise * entering
        }
}
