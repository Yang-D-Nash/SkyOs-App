package com.nash.skyos.ui.component

import androidx.compose.foundation.Canvas
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.layout.boundsInWindow
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.unit.dp
import com.airbnb.lottie.LottieProperty
import com.airbnb.lottie.compose.LottieAnimation
import com.airbnb.lottie.compose.LottieCompositionSpec
import com.airbnb.lottie.compose.LottieConstants
import com.airbnb.lottie.compose.animateLottieCompositionAsState
import com.airbnb.lottie.compose.rememberLottieComposition
import com.airbnb.lottie.compose.rememberLottieDynamicProperties
import com.airbnb.lottie.compose.rememberLottieDynamicProperty
import com.nash.skyos.R
import com.nash.skyos.ui.model.SkydownLottiePlaybackAction
import com.nash.skyos.ui.model.SkydownLottiePlaybackPolicy

internal object SkydownLottieTokens {
    const val signalWidth = 28f
    const val signalHeight = 20f
}

/** Bundled, decorative accents. They never report progress, delivery or another user's presence. */
enum class SkydownLottieCue(val rawResource: Int) {
    Horizon(R.raw.skydown_horizon),
    Signal(R.raw.skydown_signal),
    Pending(R.raw.skydown_pending),
    Attention(R.raw.skydown_attention),
    Confirmation(R.raw.skydown_confirmation),
    Guidance(R.raw.skydown_guidance),
    ;

    val repeats: Boolean get() = this == Signal || this == Pending
    val restProgress: Float get() = when (this) {
        Horizon -> 53f / 54f
        Attention, Confirmation, Guidance -> 35f / 36f
        Signal, Pending -> 0.5f
    }
}

/** No remote assets, timers, SDK calls or navigation delays. Off-screen/background loops stop. */
@Composable
fun SkydownLottieAccent(
    cue: SkydownLottieCue,
    tint: Color,
    modifier: Modifier = Modifier,
    active: Boolean = true,
) {
    // A cue replacement resets both the policy and Lottie's retained animation state.
    key(cue) {
        SkydownLottiePlayer(cue, tint, modifier, active)
    }
}

@Composable
private fun SkydownLottiePlayer(
    cue: SkydownLottieCue,
    tint: Color,
    modifier: Modifier,
    active: Boolean,
) {
    val reduceMotion = rememberSkydownReduceMotion()
    val environment = rememberSkydownMotionEnvironment()
    val hostView = LocalView.current
    var visible by remember(hostView, cue) { mutableStateOf(false) }
    val decorative = modifier.clearAndSetSemantics {}.onGloballyPositioned { coordinates ->
        val bounds = coordinates.boundsInWindow()
        visible = !bounds.isEmpty && bounds.right > 0f && bounds.bottom > 0f &&
            bounds.left < hostView.width && bounds.top < hostView.height
    }
    val composition by rememberLottieComposition(LottieCompositionSpec.RawRes(cue.rawResource))
    var policy by remember { mutableStateOf(SkydownLottiePlaybackPolicy(repeats = cue.repeats)) }
    val decision = policy.decide(
        active = active,
        visible = visible,
        foreground = environment.foreground,
        suppressed = reduceMotion || environment.lowPower,
    )
    var restDisplayed by remember { mutableStateOf(false) }
    SideEffect {
        policy = decision.nextPolicy
        // Pause retains the displayed pose, including a preceding static alternative.
        if (decision.action != SkydownLottiePlaybackAction.Pause) {
            restDisplayed = decision.action == SkydownLottiePlaybackAction.Rest
        }
    }
    val playback = animateLottieCompositionAsState(
        composition = composition,
        isPlaying = decision.action == SkydownLottiePlaybackAction.Play,
        iterations = if (cue.repeats) LottieConstants.IterateForever else 1,
        restartOnPlay = false,
    )
    val completed by remember(playback, composition) {
        derivedStateOf { composition != null && !cue.repeats && playback.isAtEnd }
    }
    LaunchedEffect(completed) {
        if (completed) policy = policy.completed()
    }
    val properties = rememberLottieDynamicProperties(
        rememberLottieDynamicProperty(LottieProperty.COLOR, tint.toArgb(), "**"),
        rememberLottieDynamicProperty(LottieProperty.STROKE_COLOR, tint.toArgb(), "**"),
    )
    if (composition == null) {
        SkydownLottieRest(cue, tint, decorative)
    } else {
        LottieAnimation(composition, progress = {
            if (decision.action == SkydownLottiePlaybackAction.Rest ||
                (decision.action == SkydownLottiePlaybackAction.Pause && restDisplayed)) {
                cue.restProgress
            } else playback.progress
        }, modifier = decorative, dynamicProperties = properties,
            contentScale = if (cue == SkydownLottieCue.Horizon) ContentScale.FillBounds else ContentScale.Fit)
    }
}

/** Stable marks keep the same layout when parsing fails or the user chooses reduced movement. */
@Composable
private fun SkydownLottieRest(cue: SkydownLottieCue, tint: Color, modifier: Modifier) {
    Canvas(modifier) {
        when (cue) {
            SkydownLottieCue.Horizon -> {
                drawLine(tint, Offset(0f, center.y), Offset(size.width, center.y),
                    strokeWidth = 1.dp.toPx(), cap = StrokeCap.Round)
                drawCircle(tint, radius = 2.dp.toPx(), center = center, style = Stroke(1.dp.toPx()))
            }
            SkydownLottieCue.Signal -> {
                listOf(0.35f, 0.65f, 0.9f, 0.55f, 0.3f).forEachIndexed { index, fraction ->
                    val x = size.width * (index + 1) / 6f
                    val halfHeight = size.height * fraction / 2f
                    drawLine(tint, Offset(x, center.y - halfHeight), Offset(x, center.y + halfHeight),
                        strokeWidth = 2.dp.toPx(), cap = StrokeCap.Round)
                }
            }
            SkydownLottieCue.Pending -> {
                repeat(3) { index ->
                    drawCircle(tint, radius = minOf(size.width / 9f, size.height / 3f) / 2f,
                        center = Offset(size.width * (index + 1) / 4f, center.y), style = Stroke(2.dp.toPx()))
                }
            }
            SkydownLottieCue.Attention -> {
                drawOval(tint, topLeft = Offset(size.width * 0.09375f, size.height * 0.09375f),
                    size = Size(size.width * 0.8125f, size.height * 0.8125f), style = Stroke(2.dp.toPx()))
                drawLine(tint, Offset(center.x, size.height * 0.28125f),
                    Offset(center.x, size.height * 0.5625f),
                    strokeWidth = 2.dp.toPx(), cap = StrokeCap.Round)
                drawOval(tint, topLeft = Offset(size.width * 0.46875f, size.height * 0.671875f),
                    size = Size(size.width * 0.0625f, size.height * 0.0625f), style = Stroke(2.dp.toPx()))
            }
            SkydownLottieCue.Confirmation -> {
                val path = Path().apply {
                    moveTo(size.width * 0.25f, size.height * 0.5f)
                    lineTo(size.width * 0.421875f, size.height * 0.671875f)
                    lineTo(size.width * 0.75f, size.height * 0.328125f)
                }
                drawPath(path, tint, style = Stroke(2.dp.toPx(), cap = StrokeCap.Round))
            }
            SkydownLottieCue.Guidance -> {
                val path = Path().apply {
                    moveTo(size.width * 0.21875f, size.height * 0.25f)
                    lineTo(size.width * 0.421875f, size.height * 0.25f)
                    lineTo(size.width * 0.59375f, size.height * 0.421875f)
                    lineTo(size.width * 0.59375f, size.height * 0.71875f)
                    moveTo(size.width * 0.40625f, size.height * 0.53125f)
                    lineTo(size.width * 0.59375f, size.height * 0.71875f)
                    lineTo(size.width * 0.78125f, size.height * 0.53125f)
                }
                drawPath(path, tint, style = Stroke(2.dp.toPx(), cap = StrokeCap.Round))
            }
        }
    }
}
