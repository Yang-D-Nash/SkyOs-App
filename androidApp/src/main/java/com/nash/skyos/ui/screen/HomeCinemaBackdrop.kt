package com.nash.skyos.ui.screen

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.draw.drawWithCache
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.layout.ContentScale
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.res.painterResource
import coil3.compose.AsyncImage
import com.nash.skyos.R
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.runtime.getValue
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.SkydownMotionTokens
import com.nash.skyos.ui.component.skydownCinematicArrival

internal object HomeCinemaLightTokens {
    const val warmX = 0.82f
    const val warmY = 0.16f
    const val coolX = 0.10f
    const val coolY = 0.42f
    const val radiusScale = 0.75f
    const val warmOpacity = 0.18f
    const val coolOpacity = 0.14f
    const val pressedWarmOpacity = 0.30f
    const val pressedCoolOpacity = 0.22f
    const val readingKnee = 0.48f
    const val readingInk = 0.46f
}

/** Own photograph, not a tiny album thumbnail. White ink uses the same protected scrim as iOS. */
@Composable
internal fun HomeCinemaBackdrop(
    imageUrl: String?, modifier: Modifier = Modifier, pressed: Boolean = false,
    lightWorld: @Composable BoxScope.() -> Unit = {},
) {
    val reduceMotion = rememberSkydownReduceMotion()
    val motion = if (reduceMotion) snap<Float>() else tween(SkydownMotionTokens.microInteractionMillis, easing = HomeCinemaPressEasing)
    val warmOpacity by animateFloatAsState(if (pressed) HomeCinemaLightTokens.pressedWarmOpacity
        else HomeCinemaLightTokens.warmOpacity, motion, label = "cinemaWarmLight")
    val coolOpacity by animateFloatAsState(if (pressed) HomeCinemaLightTokens.pressedCoolOpacity
        else HomeCinemaLightTokens.coolOpacity, motion, label = "cinemaCoolLight")
    val fallback = painterResource(R.drawable.skydown_collective_home)
    val remote = imageUrl?.takeIf { raw -> runCatching {
        val uri = java.net.URI(raw)
        uri.scheme == "https" && !uri.host.isNullOrBlank() && uri.userInfo == null
    }.getOrDefault(false) }
    Box(modifier.background(Color.Black).skydownCinematicArrival()) {
        Image(fallback, contentDescription = null, contentScale = ContentScale.Crop, modifier = Modifier.matchParentSize())
        if (remote != null) key(remote) { // Foto blendet weich über das Kollektiv-Bild, auch aus dem Cache (iOS gleich).
            var loaded by remember { mutableStateOf(false) }
            val photoAlpha by animateFloatAsState(if (loaded) 1f else 0f, if (reduceMotion) snap() else tween(600), label = "heroPhoto")
            AsyncImage(model = remote, contentDescription = null, contentScale = ContentScale.Crop, onSuccess = { loaded = true },
                modifier = Modifier.matchParentSize().graphicsLayer { alpha = photoAlpha })
        }
        Box(Modifier.matchParentSize().drawWithCache {
            val radius = maxOf(size.width, size.height) * HomeCinemaLightTokens.radiusScale
            val warm = Brush.radialGradient(listOf(Color(0.78f, 0.62f, 0.42f,
                warmOpacity), Color.Transparent),
                center = Offset(size.width * HomeCinemaLightTokens.warmX, size.height * HomeCinemaLightTokens.warmY),
                radius = radius.coerceAtLeast(1f))
            val cool = Brush.radialGradient(listOf(Color(0.30f, 0.45f, 0.56f,
                coolOpacity), Color.Transparent),
                center = Offset(size.width * HomeCinemaLightTokens.coolX, size.height * HomeCinemaLightTokens.coolY),
                radius = radius.coerceAtLeast(1f))
            onDrawBehind { drawRect(warm); drawRect(cool) }
        })
        lightWorld()
        Box(Modifier.matchParentSize().background(Brush.verticalGradient(
            0f to Color.Black.copy(alpha = 0.55f), 0.28f to Color.Black.copy(alpha = 0.10f),
            HomeCinemaLightTokens.readingKnee to Color.Black.copy(alpha = HomeCinemaLightTokens.readingInk),
            0.72f to Color.Black.copy(alpha = 0.82f),
            1f to Color.Black.copy(alpha = 0.96f))))
    }
}
