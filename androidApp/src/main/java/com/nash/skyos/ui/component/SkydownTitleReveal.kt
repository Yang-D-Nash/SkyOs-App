package com.nash.skyos.ui.component

import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.CompositingStrategy
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.graphicsLayer
import kotlin.math.PI
import kotlin.math.sin

/** Kino-Titel: one finite title sequence driven by a single linear progress. Values match iOS. */
object SkydownTitleRevealTokens {
    const val durationMillis = 2200
    const val pushScale = 1.035f
    const val edgeFeather = 0.22f
    const val lightWidth = 0.16f
    const val lightOpacity = 0.85f
    const val letterboxFraction = 0.11f
}

/** Smoothstep of [t] between [a] and [b]; 0 before, 1 after. */
fun skydownPhase(t: Float, a: Float, b: Float): Float {
    if (b <= a) return if (t >= b) 1f else 0f
    val x = ((t - a) / (b - a)).coerceIn(0f, 1f)
    return x * x * (3f - 2f * x)
}

/** The mark is uncovered left to right by a soft edge carrying a narrow light while the camera settles. */
fun Modifier.skydownTitleReveal(progress: () -> Float): Modifier = this
    .graphicsLayer {
        val push = 1f - skydownPhase(progress(), 0f, 1f)
        val s = 1f + (SkydownTitleRevealTokens.pushScale - 1f) * push
        scaleX = s; scaleY = s
        compositingStrategy = CompositingStrategy.Offscreen
    }
    .drawWithContent {
        val reveal = skydownPhase(progress(), 0.08f, 0.62f)
        drawContent()
        val w = size.width
        val feather = w * SkydownTitleRevealTokens.edgeFeather
        val edge = reveal * (w + feather)
        val light = if (reveal > 0f && reveal < 1f) sin(reveal * PI).toFloat() else 0f
        if (light > 0f) {
            val band = w * SkydownTitleRevealTokens.lightWidth
            val centre = edge - feather / 2f
            drawRect(Brush.horizontalGradient(listOf(Color.Transparent,
                Color.White.copy(alpha = SkydownTitleRevealTokens.lightOpacity * light), Color.Transparent),
                startX = centre - band / 2f, endX = centre + band / 2f),
                topLeft = Offset(centre - band / 2f, 0f), size = Size(band, size.height), blendMode = BlendMode.SrcAtop)
        }
        revealMask(edge, feather)
    }

private fun DrawScope.revealMask(edge: Float, feather: Float) {
    drawRect(Brush.horizontalGradient(listOf(Color.Black, Color.Transparent),
        startX = edge - feather, endX = edge), blendMode = BlendMode.DstIn)
}

/** A later phase of the same sequence: fades (and optionally rises) between [from] and [to]. */
fun Modifier.skydownPhaseFade(progress: () -> Float, from: Float, to: Float, risePx: Float = 0f): Modifier =
    graphicsLayer {
        val p = skydownPhase(progress(), from, to)
        alpha = p
        translationY = risePx * (1f - p)
    }

/** Cinema letterbox: the black veil lifts first, the bars hold through the title and open at the end. */
fun DrawScope.drawSkydownKinoLetterbox(progress: Float) {
    val veil = 1f - skydownPhase(progress, 0f, 0.22f)
    val bars = 1f - skydownPhase(progress, 0.72f, 1f)
    if (veil > 0f) drawRect(Color.Black.copy(alpha = veil))
    if (bars > 0f) {
        val bar = size.height * SkydownTitleRevealTokens.letterboxFraction * bars
        drawRect(Color.Black, size = Size(size.width, bar))
        drawRect(Color.Black, topLeft = Offset(0f, size.height - bar), size = Size(size.width, bar))
    }
}
