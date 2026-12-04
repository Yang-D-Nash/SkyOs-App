package com.nash.skyos.ui.component

import androidx.compose.animation.core.Animatable
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.CompositingStrategy
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.spring
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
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
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlin.math.PI
import kotlin.math.sin

/**
 * Ankunft als Choreografie (iOS `SkydownArrivalMotion.swift`, gleiche Fenster): Kopf, Einstieg und Ziele treten
 * gestaffelt mit dem Kino-Titel auf, ein einmaliger Lichtstreif läuft über „Eintreten“. Alles hängt am selben
 * endlichen Titel-Fortschritt – keine Schleifen; Reduce Motion setzt ihn sofort auf 1.
 */
object SkydownArrivalStageTokens {
    val header = 0.30f to 0.62f
    val enter = 0.48f to 0.80f
    val destinations = 0.62f to 0.94f
    val sweep = 0.80f to 1.0f
    const val riseDp = 18f
}

/** Steigt weich auf und blendet ein; `exit` (0…1) blendet beim Einstieg wieder aus. */
fun Modifier.skydownArrivalReveal(progress: () -> Float, window: Pair<Float, Float>, exit: () -> Float = { 0f }): Modifier =
    graphicsLayer {
        val t = skydownPhase(progress(), window.first, window.second)
        alpha = t * (1f - exit())
        translationY = (1f - t) * SkydownArrivalStageTokens.riseDp * density
        val scale = 0.96f + 0.04f * t
        scaleX = scale
        scaleY = scale
    }

/**
 * „Eintreten“: tritt mit dem Titel auf, federt unter dem Finger und wird beim Einstieg selbst zum Licht –
 * wächst, leuchtet, ein Pfeil schiebt sich herein. Der Rest der Ankunft blendet dahinter aus.
 */
@Composable
fun SkydownArrivalEnterButton(
    title: String,
    progress: () -> Float,
    entering: Boolean,
    ink: Color,
    cloud: Color,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val reduceMotion = rememberSkydownReduceMotion()
    val interaction = remember { MutableInteractionSource() }
    val enterSpring = if (reduceMotion) snap<Float>() else spring(dampingRatio = 0.7f, stiffness = 500f)
    val grow by animateFloatAsState(if (entering) 1f else 0f, enterSpring, label = "arrivalEnterGrow")
    val glow by animateDpAsState(if (entering) 28.dp else 10.dp,
        if (reduceMotion) snap() else spring(stiffness = 500f), label = "arrivalEnterGlow")
    Surface(
        onClick = onClick,
        shape = CircleShape,
        color = if (entering) Color.White else cloud,
        contentColor = ink,
        interactionSource = interaction,
        modifier = modifier
            .skydownArrivalReveal(progress, SkydownArrivalStageTokens.enter)
            .graphicsLayer {
                val scale = 1f + 0.08f * grow
                scaleX = scale
                scaleY = scale
            }
            .shadow(glow, CircleShape, ambientColor = cloud, spotColor = cloud)
            .skydownPressable(interaction)
            .widthIn(min = 220.dp)
            .heightIn(min = 54.dp)
            .clip(CircleShape)
            .drawWithContent {
                drawContent()
                val t = skydownPhase(progress(), SkydownArrivalStageTokens.sweep.first, SkydownArrivalStageTokens.sweep.second)
                if (t > 0f && t < 1f) {
                    // Einmaliger Lichtstreif über die Kapsel.
                    val light = sin(t * PI).toFloat()
                    val band = size.width * 0.35f
                    val x = -band + t * size.width * 1.35f
                    drawRect(Brush.horizontalGradient(
                        listOf(Color.Transparent, Color.White.copy(alpha = 0.75f * light), Color.Transparent),
                        startX = x, endX = x + band), topLeft = Offset(x, 0f),
                        size = androidx.compose.ui.geometry.Size(band, size.height))
                }
            },
    ) {
        Box(Modifier.padding(horizontal = 32.dp, vertical = 16.dp), contentAlignment = Alignment.Center) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(title, fontWeight = FontWeight.SemiBold, fontSize = 16.sp)
                if (grow > 0.01f) {
                    Icon(Icons.AutoMirrored.Filled.ArrowForward, contentDescription = null,
                        modifier = Modifier.padding(start = (10 * grow).dp).size((18 * grow).dp)
                            .graphicsLayer { alpha = grow; translationX = (1f - grow) * -8f * density })
                }
            }
        }
    }
}

/**
 * Übergabe Ankunft → Home (iOS `AnyTransition.skydownArrivalReveal`, gleiche Werte; Owner 04.12.: „vllt kommt ein
 * Reveal cooler“): Die Nacht der Ankunft liegt beim ersten Bild noch über der App und öffnet sich als wachsender Kreis
 * direkt aus „Eintreten“ – weiche Kante, ein Lichtsaum leuchtet beim Aufziehen auf und verlischt. Eine Feder trägt
 * alles; spielt nur direkt nach dem Einstieg (nicht nach Prozess-Wiederherstellung). Reduce Motion = aus.
 */
object SkydownArrivalHandoff {
    /** Von der Ankunft gesetzt, vom Reveal einmalig verbraucht. */
    @Volatile var pending = false
    /** Mitte von „Eintreten“ in Root-Koordinaten. */
    @Volatile var origin: Offset? = null
    const val durationMillis = 850
    const val feather = 0.10f
    const val rimOpacity = 0.55f
    val night = Color(0xFF04060B)
    val cloud = Color(0xFFC9D8E6)
}

@Composable
fun SkydownArrivalHandoffReveal() {
    val reduceMotion = rememberSkydownReduceMotion()
    val play = remember { SkydownArrivalHandoff.pending.also { SkydownArrivalHandoff.pending = false } }
    if (!play || reduceMotion) return
    val progress = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        progress.animateTo(1f, spring(dampingRatio = 1f, stiffness = skydownStiffness(SkydownArrivalHandoff.durationMillis)))
    }
    if (progress.value >= 0.999f) return
    Box(
        Modifier.fillMaxSize().clearAndSetSemantics {}
            .graphicsLayer { compositingStrategy = CompositingStrategy.Offscreen }
            .drawBehind {
                val p = progress.value
                val origin = SkydownArrivalHandoff.origin ?: Offset(size.width / 2f, size.height * 0.7f)
                val reach = listOf(Offset.Zero, Offset(size.width, 0f), Offset(0f, size.height), Offset(size.width, size.height))
                    .maxOf { (it - origin).getDistance() }
                val radius = maxOf(1f, reach * (1f + SkydownArrivalHandoff.feather) * p)
                drawRect(SkydownArrivalHandoff.night)
                drawCircle(
                    Brush.radialGradient(
                        0f to Color.Black, 1f - SkydownArrivalHandoff.feather to Color.Black, 1f to Color.Transparent,
                        center = origin, radius = radius,
                    ),
                    radius = radius, center = origin, blendMode = BlendMode.DstOut,
                )
                drawCircle(
                    SkydownArrivalHandoff.cloud.copy(alpha = SkydownArrivalHandoff.rimOpacity * sin(p * PI.toFloat())),
                    radius = radius * (1f - SkydownArrivalHandoff.feather / 2f), center = origin,
                    style = Stroke(width = 2.dp.toPx()),
                )
            },
    )
}
