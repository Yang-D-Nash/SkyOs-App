package com.nash.skyos.ui.component

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.LinearOutSlowInEasing
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.detectVerticalDragGestures
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.Stable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.Modifier
import androidx.compose.ui.composed
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.LayoutCoordinates
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.layout.positionOnScreen
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.toSize
import androidx.compose.ui.window.DialogWindowProvider
import kotlinx.coroutines.launch

/**
 * Hero-Moment-Fundament (Phase 0, docs/hero-moments-plan.md). iOS-Gegenstück: `SkydownHeroTransition.swift`.
 * Vollbild-Viewer laufen auf Android in eigenen Dialog-Fenstern; Shared Elements reichen nicht über Fenster.
 * Deshalb merkt sich die Quelle ihre Bildschirm-Position, und die Bühne im Dialog wächst daraus ins Vollbild
 * und schrumpft beim Schließen dorthin zurück. Reine Präsentation, keine Wiedergabe- oder Datenlogik.
 */
object SkydownHeroTokens {
    /** Öffnen: Feder ~0,38 s (Steifigkeit = (2π / 0,38)²). */
    const val openResponseSeconds = 0.38f
    const val openDampingRatio = 0.86f
    const val openStiffness = 273f
    /** Schließen/Andocken ~0,30 s. */
    const val closeDurationMillis = 300
    /** „Bewegung reduzieren“: kurzes Überblenden statt Zoom. */
    const val reduceMotionFadeMillis = 180
    /** Anteil der Bildschirmhöhe, ab dem Wischen nach unten schließt. */
    const val dismissDragFraction = 0.18f
    /** Ecken der Quelle während des Zooms, gleich Kartenradius. */
    val sourceCornerRadius = 22.dp
    /** Hinter der Bühne: ruhige Abdunklung statt animierter Unschärfe. */
    const val scrimAlpha = 0.86f
}

/** Stabile Quell-IDs, gleich wie auf iOS. */
object SkydownHeroSourceId {
    const val musicPlayer = "music.player"
    const val aiVisual = "ai.visual"
    fun videoStage(videoId: String) = "video.stage.$videoId"
    fun shopProduct(itemId: String) = "shop.product.$itemId"
    fun artistPortrait(artist: String) = "artist.portrait.$artist"
    fun profileGallery(itemId: String) = "profile.gallery.$itemId"
    const val merchGallery = "merch.gallery"
    const val videoHubHero = "video.hub.hero"
    const val homeFeaturedVideo = "home.featured.video"
}

/** Merkt sich die Bildschirm-Positionen der Hero-Quellen eines Bildschirms. Kein Compose-State: keine Recomposition. */
@Stable
class SkydownHeroRegistry {
    private val bounds = HashMap<String, Rect>()
    internal fun update(id: String, rect: Rect) { bounds[id] = rect }
    internal fun remove(id: String) { bounds.remove(id) }
    fun boundsOf(id: String?): Rect? = id?.let(bounds::get)
}

val LocalSkydownHeroRegistry = staticCompositionLocalOf<SkydownHeroRegistry?> { null }

/** Stellt eine Registry für verschachtelte Quellen bereit (spätere Phasen). */
@Composable
fun SkydownHeroScope(registry: SkydownHeroRegistry = remember { SkydownHeroRegistry() }, content: @Composable () -> Unit) {
    CompositionLocalProvider(LocalSkydownHeroRegistry provides registry, content = content)
}

private fun LayoutCoordinates.screenRect(): Rect = Rect(positionOnScreen(), size.toSize())

/** Markiert eine Vorschau als Hero-Quelle. Ohne Registry bleibt der Modifier wirkungslos. */
fun Modifier.skydownHeroSource(id: String, registry: SkydownHeroRegistry? = null): Modifier = composed {
    val target = registry ?: LocalSkydownHeroRegistry.current
    if (target == null) {
        Modifier
    } else {
        DisposableEffect(target, id) { onDispose { target.remove(id) } }
        Modifier.onGloballyPositioned { coordinates ->
            if (coordinates.isAttached) target.update(id, coordinates.screenRect())
        }
    }
}

/** Zustand einer Hero-Bühne. `close()` animiert zurück zur Quelle und ruft danach genau einmal `onClosed`. */
@Stable
class SkydownHeroStageState internal constructor(
    val origin: Rect?,
    private val onClosed: () -> Unit,
) {
    internal var closing by mutableStateOf(false)
        private set
    internal var attached = false
    private var finished = false

    fun close() {
        if (closing) return
        closing = true
        if (!attached) finish()
    }

    internal fun finish() {
        if (finished) return
        finished = true
        onClosed()
    }
}

@Composable
fun rememberSkydownHeroStageState(
    heroId: String?,
    registry: SkydownHeroRegistry? = null,
    onClosed: () -> Unit,
): SkydownHeroStageState {
    val source = registry ?: LocalSkydownHeroRegistry.current
    val currentOnClosed by rememberUpdatedState(onClosed)
    return remember(heroId, source) { SkydownHeroStageState(source?.boundsOf(heroId)) { currentOnClosed() } }
}

private fun lerp(start: Float, stop: Float, fraction: Float) = start + (stop - start) * fraction

/**
 * Bühne für den Inhalt eines Vollbild-Dialogs. Wächst aus der Quelle (Feder), schließt per Zurück, Schließen-Button
 * oder Wischen nach unten und dockt an der Quelle an. Bei „Bewegung reduzieren“ oder ohne Quelle: Überblenden.
 * [dragToDismiss] aus, wenn der Inhalt selbst vertikal blättert (z. B. Reel-Pager).
 */
@Composable
fun SkydownHeroStage(
    state: SkydownHeroStageState,
    modifier: Modifier = Modifier,
    dragToDismiss: Boolean = true,
    content: @Composable BoxScope.() -> Unit,
) {
    val reduceMotion = rememberSkydownReduceMotion()
    val view = LocalView.current
    val density = LocalDensity.current
    val scope = rememberCoroutineScope()
    val progress = remember(state) { Animatable(0f) }
    val drag = remember(state) { Animatable(0f) }
    var stageBounds by remember(state) { mutableStateOf<Rect?>(null) }
    val cornerPx = with(density) { SkydownHeroTokens.sourceCornerRadius.toPx() }

    DisposableEffect(view) {
        // Eigene Bewegung statt System-Fensteranimation; Abdunklung zeichnet die Bühne selbst.
        (view.parent as? DialogWindowProvider)?.window?.let { window ->
            window.setWindowAnimations(0)
            window.setDimAmount(0f)
        }
        onDispose { }
    }
    LaunchedEffect(state) {
        state.attached = true
        if (state.origin != null) view.performSkydownHaptic(SkydownHapticKind.Press)
        progress.animateTo(
            1f,
            if (reduceMotion || state.origin == null) {
                tween(SkydownHeroTokens.reduceMotionFadeMillis, easing = LinearOutSlowInEasing)
            } else {
                spring(dampingRatio = SkydownHeroTokens.openDampingRatio, stiffness = SkydownHeroTokens.openStiffness)
            },
        )
    }
    LaunchedEffect(state, state.closing) {
        if (!state.closing) return@LaunchedEffect
        val duration = if (reduceMotion) SkydownHeroTokens.reduceMotionFadeMillis else SkydownHeroTokens.closeDurationMillis
        val dragBack = launch { drag.animateTo(0f, tween(duration, easing = FastOutSlowInEasing)) }
        progress.animateTo(0f, tween(duration, easing = FastOutSlowInEasing))
        dragBack.join()
        if (state.origin != null) view.performSkydownHaptic(SkydownHapticKind.Selection)
        state.finish()
    }

    Box(
        modifier = modifier
            .fillMaxSize()
            .onGloballyPositioned { stageBounds = it.screenRect() }
            .pointerInput(state, dragToDismiss) {
                if (!dragToDismiss) return@pointerInput
                detectVerticalDragGestures(
                    onVerticalDrag = { change, amount ->
                        if (state.closing) return@detectVerticalDragGestures
                        val next = (drag.value + amount).coerceAtLeast(0f)
                        if (next != drag.value) {
                            change.consume()
                            scope.launch { drag.snapTo(next) }
                        }
                    },
                    onDragEnd = {
                        if (drag.value > size.height * SkydownHeroTokens.dismissDragFraction) {
                            state.close()
                        } else {
                            scope.launch {
                                drag.animateTo(0f, spring(dampingRatio = SkydownHeroTokens.openDampingRatio,
                                    stiffness = SkydownHeroTokens.openStiffness))
                            }
                        }
                    },
                    onDragCancel = { scope.launch { drag.animateTo(0f) } },
                )
            },
    ) {
        Box(
            Modifier
                .fillMaxSize()
                .graphicsLayer {
                    val height = stageBounds?.height ?: 0f
                    val dragFraction = if (height > 0f) (drag.value / height).coerceIn(0f, 1f) else 0f
                    alpha = (progress.value * (1f - dragFraction * 1.4f)).coerceIn(0f, 1f)
                }
                .background(Color.Black.copy(alpha = SkydownHeroTokens.scrimAlpha)),
        )
        Box(
            Modifier
                .fillMaxSize()
                .graphicsLayer {
                    val p = progress.value
                    val origin = state.origin
                    val stage = stageBounds
                    val height = stage?.height ?: 0f
                    val dragFraction = if (height > 0f) (drag.value / height).coerceIn(0f, 1f) else 0f
                    val dragScale = 1f - dragFraction * 0.22f
                    if (reduceMotion || origin == null || stage == null || stage.width <= 0f) {
                        alpha = p.coerceIn(0f, 1f)
                        translationY = drag.value
                        scaleX = dragScale
                        scaleY = dragScale
                    } else {
                        val startScale = (origin.width / stage.width).coerceIn(0.2f, 1f)
                        val scale = lerp(startScale, 1f, p) * dragScale
                        scaleX = scale
                        scaleY = scale
                        translationX = lerp(origin.center.x - stage.center.x, 0f, p)
                        translationY = lerp(origin.center.y - stage.center.y, 0f, p) + drag.value
                        alpha = (p * 2.4f).coerceIn(0f, 1f)
                    }
                    val corner = maxOf(lerp(cornerPx / maxOf(scaleX, 0.2f), 0f, p), cornerPx * dragFraction * 4f)
                    shape = RoundedCornerShape(corner)
                    clip = corner > 0.5f
                },
            content = content,
        )
    }
}
