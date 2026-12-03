package com.nash.skyos.ui.component

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.spring
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.animation.togetherWith
import androidx.compose.material3.Badge
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.graphicsLayer

/**
 * Hero-Phase 4: Warenkorb-Zähler springt sichtbar, wenn die Anzahl steigt, und die Ziffer wechselt nach oben
 * (wie iOS `numericText` + Puls). Reine Darstellung der vorhandenen Anzahl; Reduce Motion: ohne Bewegung.
 */
@Composable
fun SkydownCartCountBadge(count: Int, modifier: Modifier = Modifier) {
    if (count <= 0) return
    val reduceMotion = rememberSkydownReduceMotion()
    val pulse = remember { Animatable(1f) }
    var previous by remember { mutableIntStateOf(count) }
    LaunchedEffect(count) {
        if (count > previous && !reduceMotion) {
            pulse.animateTo(1.25f, spring(dampingRatio = 0.5f, stiffness = 800f))
            pulse.animateTo(1f, spring(dampingRatio = 0.7f, stiffness = 340f))
        }
        previous = count
    }
    Badge(modifier.graphicsLayer { scaleX = pulse.value; scaleY = pulse.value }) {
        AnimatedContent(targetState = count, transitionSpec = {
            if (reduceMotion) fadeIn() togetherWith fadeOut()
            else (slideInVertically { it } + fadeIn()) togetherWith (slideOutVertically { -it } + fadeOut())
        }, label = "cartCount") { value -> Text(if (value > 99) "99+" else value.toString()) }
    }
}
