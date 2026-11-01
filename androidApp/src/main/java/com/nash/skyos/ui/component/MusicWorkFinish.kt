package com.nash.skyos.ui.component

import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.foundation.border
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.dropShadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.shadow.Shadow
import androidx.compose.ui.unit.DpOffset
import androidx.compose.ui.unit.dp

internal object MusicWorkFinishTokens {
    const val artworkRadius = 14f
    const val artworkShadow = 6f
    const val restingShadow = 8f
    const val activeShadow = 2f
    const val restingOffset = 4f
    const val activeOffset = 1f
    const val rimOpacity = 0.18f
    const val duration = 0.20f
}

internal fun Modifier.musicWorkArtworkFinish(rim: Color): Modifier = this
    .dropShadow(RoundedCornerShape(MusicWorkFinishTokens.artworkRadius.dp), Shadow(
        radius = MusicWorkFinishTokens.artworkShadow.dp, color = Color.Black.copy(alpha = 0.18f),
        offset = DpOffset(0.dp, MusicWorkFinishTokens.restingOffset.dp)))
    .border(1.dp, rim.copy(alpha = MusicWorkFinishTokens.rimOpacity), RoundedCornerShape(MusicWorkFinishTokens.artworkRadius.dp))

/** Only bounded cover/control depth. The caller still owns the native interaction and real player. */
@Composable
internal fun Modifier.musicWorkTransportFinish(rim: Color, active: Boolean, enabled: Boolean): Modifier {
    val reduceMotion = rememberSkydownReduceMotion()
    val spec = if (reduceMotion) snap<androidx.compose.ui.unit.Dp>() else tween((MusicWorkFinishTokens.duration * 1000).toInt())
    val radius by animateDpAsState((if (active) MusicWorkFinishTokens.activeShadow else MusicWorkFinishTokens.restingShadow).dp,
        spec, label = "musicTransportDepth")
    val offset by animateDpAsState((if (active) MusicWorkFinishTokens.activeOffset else MusicWorkFinishTokens.restingOffset).dp,
        spec, label = "musicTransportOffset")
    return this.dropShadow(CircleShape, Shadow(radius = radius, color = Color.Black.copy(alpha = if (enabled) 0.22f else 0f),
        offset = DpOffset(0.dp, offset))).border(1.dp, rim.copy(alpha = MusicWorkFinishTokens.rimOpacity), CircleShape)
}
