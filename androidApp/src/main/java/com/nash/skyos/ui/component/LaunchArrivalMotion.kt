package com.nash.skyos.ui.component

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.LinearOutSlowInEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material3.Icon
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlin.math.PI
import kotlin.math.sin

/**
 * Kopf und Ziele setzen sich mit dem Titel, ein einmaliger Lichtstreif läuft über „Eintreten“.
 * Alles hängt am selben
 * endlichen Titel-Fortschritt – keine Schleifen; Reduce Motion setzt ihn sofort auf 1.
 */
object SkydownArrivalStageTokens {
    val header = 0.30f to 0.62f
    val destinations = 0.62f to 0.94f
    val sweep = 0.80f to 1.0f
    const val riseDp = 8f
}

/** Setzt sichtbare Elemente, sobald der Fortschritt ihr Fenster erreicht. */
fun Modifier.skydownArrivalReveal(progress: () -> Float, window: Pair<Float, Float>): Modifier =
    graphicsLayer {
        val t = skydownPhase(progress(), window.first, window.second)
        alpha = 0.82f + 0.18f * t
        translationY = (1f - t) * SkydownArrivalStageTokens.riseDp * density
    }

/** Der Pfeil bleibt lesbar, während die Kapsel mit der gemeinsamen Druckfeder reagiert. */
@Composable
fun SkydownArrivalEnterButton(
    title: String,
    progress: () -> Float,
    ink: Color,
    cloud: Color,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val interaction = remember { MutableInteractionSource() }
    Surface(
        onClick = onClick,
        shape = CircleShape,
        color = Color.Transparent,
        contentColor = ink,
        border = BorderStroke(1.dp, Color.White.copy(alpha = 0.35f)),
        interactionSource = interaction,
        modifier = modifier
            .shadow(12.dp, CircleShape, ambientColor = cloud, spotColor = cloud)
            .skydownPressable(interaction)
            .widthIn(min = 220.dp)
            .heightIn(min = 54.dp),
    ) {
        Box(
            Modifier
                .background(Brush.verticalGradient(listOf(cloud, cloud.copy(alpha = 0.78f))))
                .drawWithContent {
                    drawContent()
                    val t = skydownPhase(progress(), SkydownArrivalStageTokens.sweep.first, SkydownArrivalStageTokens.sweep.second)
                    if (t > 0f && t < 1f) {
                        val light = sin(t * PI).toFloat()
                        val band = size.width * 0.35f
                        val x = -band + t * size.width * 1.35f
                        drawRect(Brush.horizontalGradient(
                            listOf(Color.Transparent, Color.White.copy(alpha = 0.75f * light), Color.Transparent),
                            startX = x, endX = x + band), topLeft = Offset(x, 0f),
                            size = Size(band, size.height))
                    }
                }
                .padding(horizontal = 32.dp, vertical = 12.dp),
            contentAlignment = Alignment.Center,
        ) {
            Row(horizontalArrangement = Arrangement.spacedBy(10.dp), verticalAlignment = Alignment.CenterVertically) {
                Text(title, fontWeight = FontWeight.SemiBold, fontSize = 16.sp)
                Icon(Icons.AutoMirrored.Filled.ArrowForward, contentDescription = null, modifier = Modifier.size(18.dp))
            }
        }
    }
}

/** Schnelle Tonblende von der Nacht in die gewählte Szene. SwiftUI nutzt dieselbe Dauer und Kurve. */
object SkydownArrivalHandoffTokens {
    const val durationMillis = 360
    val night = Color(0xFF04060B)
}

@Composable
fun SkydownArrivalHandoffDissolve(onFinished: () -> Unit) {
    val reduceMotion = rememberSkydownReduceMotion()
    val finish by rememberUpdatedState(onFinished)
    val opacity = remember { Animatable(1f) }
    LaunchedEffect(reduceMotion) {
        if (!reduceMotion) {
            opacity.animateTo(0f, tween(SkydownArrivalHandoffTokens.durationMillis, easing = LinearOutSlowInEasing))
        }
        finish()
    }
    if (!reduceMotion) {
        Box(Modifier.fillMaxSize().clearAndSetSemantics {}.drawBehind {
            drawRect(SkydownArrivalHandoffTokens.night.copy(alpha = opacity.value))
        })
    }
}
