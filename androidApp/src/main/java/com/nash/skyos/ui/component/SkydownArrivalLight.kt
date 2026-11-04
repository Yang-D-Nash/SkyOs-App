package com.nash.skyos.ui.component

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.PowerManager
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.tween
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawWithCache
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.graphics.drawOutline
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import kotlinx.coroutines.delay

/** Finite edge reflection, aligned with SwiftUI. No shimmer over content or looping work. */
internal object SkydownArrivalLightTokens {
    const val delayMillis = 100
    const val durationMillis = 900
    const val edgeWidth = 1.5f
    const val peakAlpha = 0.42f
    const val topEdgeFraction = 0.35f
}

internal data class SkydownMotionEnvironment(val foreground: Boolean, val lowPower: Boolean)

@Composable
internal fun rememberArrivalEnergyAllowed(): Boolean {
    val environment = rememberSkydownMotionEnvironment()
    return environment.foreground && !environment.lowPower
}

/** Background pauses a cue; low-power mode presents its static alternative. */
@Composable
internal fun rememberSkydownMotionEnvironment(): SkydownMotionEnvironment {
    val context = LocalContext.current.applicationContext
    val owner = LocalLifecycleOwner.current
    val power = remember(context) { context.getSystemService(PowerManager::class.java) }
    var lowPower by remember { mutableStateOf(power?.isPowerSaveMode == true) }
    var foreground by remember(owner) { mutableStateOf(owner.lifecycle.currentState.isAtLeast(Lifecycle.State.RESUMED)) }
    DisposableEffect(context, owner, power) {
        var observing = true
        var registered = false
        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                if (observing) lowPower = power?.isPowerSaveMode == true
            }
        }
        val observer = LifecycleEventObserver { _, _ ->
            if (observing) {
                foreground = owner.lifecycle.currentState.isAtLeast(Lifecycle.State.RESUMED)
                lowPower = !registered || power?.isPowerSaveMode == true
            }
        }
        try {
            ContextCompat.registerReceiver(context, receiver, IntentFilter(PowerManager.ACTION_POWER_SAVE_MODE_CHANGED), ContextCompat.RECEIVER_NOT_EXPORTED)
            registered = true
        } catch (_: SecurityException) {
            lowPower = true // No decorative motion when the energy policy cannot be observed.
        }
        owner.lifecycle.addObserver(observer)
        onDispose {
            observing = false
            owner.lifecycle.removeObserver(observer)
            if (registered) context.unregisterReceiver(receiver)
        }
    }
    return SkydownMotionEnvironment(foreground = foreground, lowPower = lowPower)
}

@Composable
fun Modifier.skydownArrivalLight(shape: Shape, accent: Color, enabled: Boolean = true, topOnly: Boolean = false): Modifier {
    if (!enabled) return this
    val reduceMotion = rememberSkydownReduceMotion()
    val energyAllowed = rememberArrivalEnergyAllowed()
    val permitted = enabled && !reduceMotion && energyAllowed
    val progress = remember { Animatable(1f) }
    var played by remember { mutableStateOf(false) }
    LaunchedEffect(permitted) {
        if (!permitted) progress.snapTo(1f)
        else if (!played) {
            played = true
            progress.snapTo(0f)
            delay(SkydownArrivalLightTokens.delayMillis.toLong())
            progress.animateTo(1f, tween(SkydownArrivalLightTokens.durationMillis, easing = LinearEasing))
        }
    }
    return drawWithCache {
        val outline = shape.createOutline(size, layoutDirection, this)
        val stroke = Stroke(SkydownArrivalLightTokens.edgeWidth.dp.toPx())
        onDrawWithContent {
            drawContent()
            val p = progress.value
            if (permitted && p > 0f && p < 1f && size.width > 0f) {
                val start = size.width * (p * 2f - .6f)
                clipRect(bottom = size.height * if (topOnly) SkydownArrivalLightTokens.topEdgeFraction else 1f) {
                    drawOutline(outline, Brush.linearGradient(
                        listOf(Color.Transparent, accent.copy(alpha = SkydownArrivalLightTokens.peakAlpha), Color.Transparent),
                        start = Offset(start, 0f), end = Offset(start + size.width * .4f, 0f)), style = stroke)
                }
            }
        }
    }
}
