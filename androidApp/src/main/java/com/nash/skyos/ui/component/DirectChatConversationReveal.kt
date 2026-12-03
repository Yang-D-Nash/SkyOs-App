package com.nash.skyos.ui.component

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.graphicsLayer

/**
 * SKYDOWN Deep, Phase 7: Wechsel Liste ⇄ Unterhaltung federt auf – gleiche Feder wie der iOS-Zoom
 * aus der Zeile. Reduce Motion: kein Federschlag. Nur Darstellung, kein Chat-Zustand.
 */
@Composable
fun rememberDirectChatConversationReveal(chatId: String?): Animatable<Float, *> {
    val reveal = remember { Animatable(1f) }
    val reduceMotion = rememberSkydownReduceMotion()
    LaunchedEffect(chatId) {
        if (reduceMotion) reveal.snapTo(1f) else {
            reveal.snapTo(0f)
            reveal.animateTo(1f, spring(dampingRatio = 0.82f, stiffness = Spring.StiffnessMediumLow))
        }
    }
    return reveal
}

fun Modifier.directChatConversationReveal(reveal: Animatable<Float, *>): Modifier = graphicsLayer {
    val p = reveal.value
    scaleX = 0.94f + 0.06f * p; scaleY = scaleX; alpha = 0.4f + 0.6f * p
}
