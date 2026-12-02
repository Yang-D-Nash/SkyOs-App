package com.nash.skyos.ui.component

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.tween
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.composed
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.graphics.graphicsLayer

internal object SkydownCinematicArrivalTokens {
    const val durationMillis = 680f
    const val initialScale = 1.045f
    const val initialOpacity = 0.65f
}

/** Decorative artwork only. No click, layout, player, network or delayed controls. */
fun Modifier.skydownCinematicArrival(): Modifier = composed {
    val reduceMotion = rememberSkydownReduceMotion()
    val energyAllowed = rememberArrivalEnergyAllowed()
    val permitted = !reduceMotion && energyAllowed
    val progress = remember { Animatable(1f) }
    var played by remember { mutableStateOf(false) }
    LaunchedEffect(permitted) {
        if (!permitted) progress.snapTo(1f)
        else if (!played) {
            played = true
            progress.snapTo(0f)
            progress.animateTo(1f, tween(SkydownCinematicArrivalTokens.durationMillis.toInt(),
                easing = CubicBezierEasing(0.17f, 0.92f, 0.26f, 1f)))
        }
    }
    clipToBounds().graphicsLayer {
        val p = if (permitted) progress.value else 1f
        val scale = 1f + (SkydownCinematicArrivalTokens.initialScale - 1f) * (1f - p)
        scaleX = scale
        scaleY = scale
        alpha = SkydownCinematicArrivalTokens.initialOpacity + (1f - SkydownCinematicArrivalTokens.initialOpacity) * p
        clip = true
    }
}
