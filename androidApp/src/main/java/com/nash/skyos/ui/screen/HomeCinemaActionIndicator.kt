package com.nash.skyos.ui.screen

import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.runtime.State
import com.nash.skyos.ui.component.SkydownMotionTokens
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.NorthEast
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.dropShadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.shadow.Shadow
import androidx.compose.ui.unit.DpOffset
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.component.rememberSkydownReduceMotion

internal object HomeCinemaFinishTokens {
    const val indicatorSize = 48f
    const val iconSize = 18f
    const val restingShadow = 8f
    const val pressedShadow = 2f
    const val restingOffset = 5f
    const val pressedOffset = 1f
    const val arrowTravel = 2f
    const val bridgeHeight = 24f
    const val titleShadow = 10f
    const val pressSeconds = 0.16f
}
internal val HomeCinemaPressEasing = CubicBezierEasing(0.17f, 0.92f, 0.26f, 1f)

/** Counterpart of the SwiftUI poster style; the scene keeps native input ownership. */
@Composable
internal fun homeCinemaPosterAlpha(pressed: Boolean): State<Float> {
    val reduceMotion = rememberSkydownReduceMotion()
    return animateFloatAsState(if (pressed) 0.98f else 1f,
        if (reduceMotion) snap() else tween(SkydownMotionTokens.microInteractionMillis, easing = HomeCinemaPressEasing), label = "cinemaPosterPress")
}

/** Small bounded material only; existing native TextButton owns input, never a second gesture layer. */
@Composable
internal fun HomeCinemaActionIndicator(interaction: MutableInteractionSource) {
    val pressed by interaction.collectIsPressedAsState()
    val reduceMotion = rememberSkydownReduceMotion()
    val spec = if (reduceMotion) snap<androidx.compose.ui.unit.Dp>()
        else tween((HomeCinemaFinishTokens.pressSeconds * 1000).toInt(), easing = HomeCinemaPressEasing)
    val depth by animateDpAsState((if (pressed) HomeCinemaFinishTokens.pressedShadow
        else HomeCinemaFinishTokens.restingShadow).dp, spec, label = "cinemaActionDepth")
    val travel by animateDpAsState((if (reduceMotion || !pressed) 0f else HomeCinemaFinishTokens.arrowTravel).dp,
        spec, label = "cinemaActionArrow")
    val shadowOffset by animateDpAsState((if (pressed) HomeCinemaFinishTokens.pressedOffset
        else HomeCinemaFinishTokens.restingOffset).dp, spec, label = "cinemaActionOffset")
    val colors = MaterialTheme.colorScheme
    Box(Modifier.size(HomeCinemaFinishTokens.indicatorSize.dp)
        .dropShadow(CircleShape, Shadow(radius = depth, color = Color.Black.copy(alpha = 0.22f),
            offset = DpOffset(0.dp, shadowOffset)))
        .background(colors.background, CircleShape)
        .background(Brush.linearGradient(listOf(Color.White.copy(alpha = 0.14f), Color.White.copy(alpha = 0.02f))), CircleShape)
        .border(1.dp, colors.onBackground.copy(alpha = 0.18f), CircleShape),
        contentAlignment = Alignment.Center) {
        Icon(Icons.Default.NorthEast, contentDescription = null, tint = colors.onBackground,
            modifier = Modifier.size(HomeCinemaFinishTokens.iconSize.dp).offset {
                IntOffset(travel.roundToPx(), (-travel).roundToPx())
            })
    }
}
