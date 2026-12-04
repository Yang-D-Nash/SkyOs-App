package com.nash.skyos.ui.component

import android.animation.ValueAnimator
import android.content.Context
import android.database.ContentObserver
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.FiniteAnimationSpec
import androidx.compose.animation.core.LinearOutSlowInEasing
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.State
import androidx.compose.runtime.compositionLocalOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.IntSize

/**
 * Calm “premium” motion language aligned with iOS `SkydownMotion`: ease-out, ~150–280ms,
 * no bouncy springs for standard UI.
 */
object SkydownMotionTokens {
    /** Lebendiges Loslassen (iOS `SkydownMotion.pressRelease`: response 0,32 s, Dämpfung 0,68). */
    const val releaseDampingRatio = 0.68f
    const val releaseStiffness = 385f
    const val primaryEnterDurationMillis = 280
    const val primaryExitDurationMillis = 240
    const val overlayEnterDurationMillis = 300
    const val overlayExitDurationMillis = 230
    const val statusEnterDurationMillis = 200
    const val statusExitDurationMillis = 180
    /// Subtle stagger for first-paint reveals (keep short; no “cascade” feel).
    const val staggerStepMillis = 22
    const val premiumAccentTransitionMillis = 310
    const val premiumLabelTransitionMillis = 260
    const val dockSelectionDurationMillis = 240
    const val microInteractionMillis = 160
    const val priceCountMillis = 620
    const val pressDurationMillis = microInteractionMillis
    const val selectionCrossFadeMillis = 260
    const val contentRevealEnterMillis = 300
    const val contentRevealExitMillis = 190
    /// Nav fade-in lead (works with [LinearOutSlowInEasing]).
    const val navFadeLeadMillis = 28
}

/**
 * Signature settle curve: quick start, long controlled deceleration — not Material default,
 * not elastic.
 */
val SkydownStandardEasing = CubicBezierEasing(0.2f, 0.96f, 0.3f, 1f)

/** Crisp departures for dismissals and route exits. */
val SkydownExitEasing = CubicBezierEasing(0.4f, 0f, 1f, 1f)

/** Feder mit iOS-`response` (Sekunden) → Compose-Steifigkeit: k = (2π / response)². */
fun skydownStiffness(responseMillis: Int): Float {
    val response = (responseMillis.coerceAtLeast(16)) / 1000f
    val omega = (2f * Math.PI.toFloat()) / response
    return omega * omega
}

/** Druck: antwortet sofort und straff (iOS `SkydownMotion.pressInteraction`: response 0,16 s, Dämpfung 0,86). */
fun <T> skydownPressTween(): FiniteAnimationSpec<T> = spring(
    dampingRatio = 0.86f,
    stiffness = skydownStiffness(160),
)

/**
 * Standard für Float/Farbe/Größe. Stand 2026/27 (Material 3 Expressive, Apple HIG): ohne Verzögerung eine
 * kritisch gedämpfte Feder (iOS `.smooth`) – unterbrechbar und geschwindigkeitserhaltend, kein Ruck beim
 * Richtungswechsel. Mit Verzögerung (gestaffelte Auftritte) bleibt die bewährte Kurve.
 */
fun <T> skydownTween(
    durationMillis: Int,
    delayMillis: Int = 0,
): FiniteAnimationSpec<T> = if (delayMillis == 0) {
    spring(dampingRatio = Spring.DampingRatioNoBouncy, stiffness = skydownStiffness(durationMillis))
} else {
    tween(durationMillis = durationMillis, delayMillis = delayMillis, easing = SkydownStandardEasing)
}

/** Spec tuned for overlays and leaves (slightly faster than enter). */
fun <T> skydownExitTween(
    durationMillis: Int,
    delayMillis: Int = 0,
): FiniteAnimationSpec<T> = tween(
    durationMillis = durationMillis,
    delayMillis = delayMillis,
    easing = SkydownExitEasing,
)

/**
 * Parity with iOS `accessibilityReduceMotion` until the app pins Compose UI with [androidx.compose.ui.platform.LocalReduceMotion].
 * Combines [ValueAnimator.areAnimatorsEnabled] (animator duration scale) with window/transition scales so OEM
 * “remove animations” / transition-only tuning is respected when it does not zero the animator scale alone.
 */
fun readSkydownReduceMotion(context: Context): Boolean {
    if (!ValueAnimator.areAnimatorsEnabled()) {
        return true
    }
    return try {
        val resolver = context.applicationContext.contentResolver
        val animator = Settings.Global.getFloat(resolver, Settings.Global.ANIMATOR_DURATION_SCALE, 1f)
        val transition = Settings.Global.getFloat(resolver, Settings.Global.TRANSITION_ANIMATION_SCALE, 1f)
        val window = Settings.Global.getFloat(resolver, Settings.Global.WINDOW_ANIMATION_SCALE, 1f)
        animator == 0f || transition == 0f || window == 0f
    } catch (_: Throwable) {
        false
    }
}

private val LocalSkydownReduceMotion = compositionLocalOf<State<Boolean>?> { null }

/** Share the State reference: only consumers reading its value recompose on settings changes. */
@Composable
fun ProvideSkydownMotionPolicy(content: @Composable () -> Unit) {
    val state = LocalSkydownReduceMotion.current ?: rememberObservedSkydownReduceMotion()
    CompositionLocalProvider(LocalSkydownReduceMotion provides state, content = content)
}

@Composable
fun rememberSkydownReduceMotion(): Boolean =
    (LocalSkydownReduceMotion.current ?: rememberObservedSkydownReduceMotion()).value

/** Standalone/previews retain observation even when used outside SkydownTheme. */
@Composable
private fun rememberObservedSkydownReduceMotion(): State<Boolean> {
    val context = LocalContext.current
    val lifecycleOwner = LocalLifecycleOwner.current
    val reduceMotion = remember(context) { mutableStateOf(readSkydownReduceMotion(context)) }
    DisposableEffect(lifecycleOwner, context) {
        reduceMotion.value = readSkydownReduceMotion(context)
        val resolver = context.applicationContext.contentResolver
        var observing = true
        val settingsObserver = object : ContentObserver(Handler(Looper.getMainLooper())) {
            override fun onChange(selfChange: Boolean) {
                if (observing) reduceMotion.value = readSkydownReduceMotion(context)
            }
        }
        var observingSettings = false
        try {
            listOf(Settings.Global.ANIMATOR_DURATION_SCALE, Settings.Global.TRANSITION_ANIMATION_SCALE,
                Settings.Global.WINDOW_ANIMATION_SCALE).forEach { setting ->
                resolver.registerContentObserver(Settings.Global.getUriFor(setting), false, settingsObserver)
                observingSettings = true
            }
        } catch (_: SecurityException) {
            // Restricted OEMs retain the resume-time fallback below.
        }
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_RESUME) {
                reduceMotion.value = readSkydownReduceMotion(context)
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose {
            observing = false
            lifecycleOwner.lifecycle.removeObserver(observer)
            if (observingSettings) resolver.unregisterContentObserver(settingsObserver)
        }
    }
    return reduceMotion
}

/**
 * Spec for `Modifier.animateContentSize`: instant when reduce motion is preferred,
 * otherwise the standard content-reveal tween (Cart / Order strips, track rows, toasts).
 */
@Composable
fun skydownContentSizeRevealSpec(durationMillis: Int = SkydownMotionTokens.contentRevealEnterMillis): FiniteAnimationSpec<IntSize> {
    val reduceMotion = rememberSkydownReduceMotion()
    return if (reduceMotion) {
        snap()
    } else {
        tween(
            durationMillis = durationMillis,
            easing = SkydownStandardEasing,
        )
    }
}

/**
 * Fade spec for `Crossfade` and similar small surface swaps
 * (parity with iOS `SkydownMotion.preferredStatusTransition` feel).
 */
@Composable
fun skydownCrossfadeSpec(): FiniteAnimationSpec<Float> {
    val reduceMotion = rememberSkydownReduceMotion()
    return if (reduceMotion) {
        snap()
    } else {
        skydownTween(SkydownMotionTokens.statusEnterDurationMillis)
    }
}

@Composable
fun Modifier.skydownLuminousSweep(
    shape: Shape,
    accent: Color = Color.White,
    alpha: Float = 0.18f,
): Modifier =
    graphicsLayer {
        clip = true
        this.shape = shape
    }.drawWithContent {
        drawContent()

        val sweepWidth = size.width * 0.28f
        drawRect(
            brush = Brush.linearGradient(
                colors = listOf(
                    Color.Transparent,
                    Color.White.copy(alpha = alpha * 0.92f),
                    accent.copy(alpha = alpha),
                    Color.Transparent,
                ),
                start = Offset.Zero,
                end = Offset(sweepWidth, size.height),
            ),
            topLeft = Offset(
                x = size.width * 0.22f,
                y = -size.height * 0.18f,
            ),
            size = Size(sweepWidth, size.height * 1.5f),
            blendMode = BlendMode.Screen,
        )
    }
