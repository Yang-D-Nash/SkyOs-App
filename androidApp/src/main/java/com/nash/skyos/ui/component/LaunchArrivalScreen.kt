package com.nash.skyos.ui.component

import androidx.compose.ui.layout.boundsInRoot
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.foundation.background
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.PlayCircle
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.FastOutLinearInEasing
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalView
import kotlinx.coroutines.launch
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.ImageShader
import androidx.compose.ui.graphics.ShaderBrush
import androidx.compose.ui.graphics.TileMode
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.imageResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle

private val ArrivalNight = Color(0xFF04060B)
private val ArrivalNavy = Color(0xFF0A1626)
private val ArrivalDusk = Color(0xFF14273D)
private val ArrivalCloud = Color(0xFFC9D8E6)

/**
 * SKYDOWN Deep arrival matching the iOS hierarchy: the skyline mark over a night sky,
 * one way in, quiet direct routes. No startup fetch, forced media or timed delay.
 */
@Composable
fun LaunchArrivalScreen(onOpenHome: () -> Unit, onOpenMusic: () -> Unit,
    onOpenVideography: () -> Unit, onOpenShop: () -> Unit, onReplayIntro: () -> Unit) {
    // The arrival is always night: brand colours from the SKYDOWN skyline logo.
    val night = MaterialTheme.colorScheme.let { base ->
        darkColorScheme(primary = ArrivalCloud, onPrimary = ArrivalNight, background = ArrivalNight,
            surface = ArrivalNavy, onSurface = Color(0xFFF5F2EA), onSurfaceVariant = Color(0xFFB8C6D4),
            secondary = base.secondary, error = base.error)
    }
    val grain = ImageBitmap.imageResource(R.drawable.skydown_film_grain)
    // Kino-Titel entrance: the veil lifts, letterbox bars hold through the title, then open.
    // Same finite timeline as the opening stage. Controls stay usable throughout.
    val reduceMotion = rememberSkydownReduceMotion()
    var entered by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) { entered = true }
    // Einstieg als eigener Moment: sofortige Antwort (Haptik, Kamera fährt ins Licht), danach der Wechsel.
    var entering by remember { mutableStateOf(false) }
    val push = remember { Animatable(0f) }
    // Position des Einstiegs-Buttons; dort geht das Licht auf.
    var entryOrigin by remember { mutableStateOf<Offset?>(null) }
    val scope = rememberCoroutineScope()
    val view = LocalView.current
    val enter: (() -> Unit) -> Unit = enter@{ action ->
        if (entering) return@enter
        entering = true
        view.performSkydownHaptic(SkydownHapticKind.Success)
        if (reduceMotion) action() else scope.launch {
            push.animateTo(1f, tween(SkydownEntryTokens.pushDurationMillis, easing = FastOutLinearInEasing))
            SkydownArrivalHandoff.origin = entryOrigin
            SkydownArrivalHandoff.pending = true
            action()
        }
    }
    val titleProgress by animateFloatAsState(if (entered || reduceMotion) 1f else 0f,
        if (reduceMotion) snap() else tween(SkydownTitleRevealTokens.durationMillis, easing = LinearEasing),
        label = "arrivalTitle")
    MaterialTheme(colorScheme = night, typography = MaterialTheme.typography, shapes = MaterialTheme.shapes) {
        BoxWithConstraints(Modifier.fillMaxSize().background(ArrivalNight).drawBehind {
            drawRect(Brush.radialGradient(0f to ArrivalDusk, 0.45f to ArrivalNavy, 1f to ArrivalNight,
                center = Offset(size.width / 2f, size.height * 0.36f), radius = maxOf(size.height * 0.62f, 1f)))
            drawRect(ShaderBrush(ImageShader(grain, TileMode.Repeated, TileMode.Repeated)), alpha = 0.10f,
                blendMode = BlendMode.Overlay)
            if (push.value > 0f) {
                // Licht geht aus dem gedrückten Button auf und füllt den Raum.
                val origin = entryOrigin ?: Offset(size.width / 2f, size.height * 0.7f)
                val radius = maxOf(size.width, size.height) * SkydownEntryTokens.bloomScale / 2f * push.value.coerceAtLeast(0.04f)
                drawRect(Brush.radialGradient(
                    listOf(ArrivalCloud.copy(alpha = SkydownEntryTokens.lightOpacity * push.value), Color.Transparent),
                    center = origin, radius = radius))
            }
        }.safeDrawingPadding().testTag("launch.arrival"), contentAlignment = Alignment.TopCenter) {
            val screenHeight = maxHeight
            Column(Modifier.widthIn(max = 620.dp).fillMaxWidth().heightIn(min = screenHeight)
                .graphicsLayer {
                    val scale = 1f + (SkydownEntryTokens.pushScale - 1f) * push.value
                    scaleX = scale
                    scaleY = scale
                }
                .verticalScroll(rememberScrollState(), enabled = !entering)
                .padding(horizontal = SkydownUiTokens.screenHorizontalPadding)
                .padding(top = SkydownUiTokens.screenTopPadding, bottom = 32.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.screenSectionSpacing)) {
                // Gestaffelter Auftritt; beim Einstieg blendet alles außer „Eintreten“ aus (iOS gleich).
                val progress = { titleProgress }
                val exit = { push.value }
                Box(Modifier.skydownArrivalReveal(progress, SkydownArrivalStageTokens.header, exit)) {
                    ArrivalHeader { if (!entering) onReplayIntro() }
                }
                Box(Modifier.graphicsLayer { alpha = 1f - push.value }) {
                    SkydownOpeningStage(title = stringResource(R.string.arrival_tagline), message = "")
                }
                SkydownArrivalEnterButton(title = stringResource(R.string.arrival_enter), progress = progress,
                    entering = entering, ink = ArrivalNight, cloud = ArrivalCloud, onClick = { enter(onOpenHome) },
                    modifier = Modifier.testTag("launch.open_home")
                        .onGloballyPositioned { if (!entering) entryOrigin = it.boundsInRoot().center })
                Box(Modifier.skydownArrivalReveal(progress, SkydownArrivalStageTokens.destinations, exit)) {
                    ArrivalDestinations({ enter(onOpenMusic) }, { enter(onOpenVideography) }, { enter(onOpenShop) })
                }
            }
            Box(Modifier.matchParentSize().clearAndSetSemantics {}.drawBehind {
                if (titleProgress < 1f) drawSkydownKinoLetterbox(titleProgress)
            })
        }
    }
}

@Composable
private fun ArrivalHeader(onReplayIntro: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    FlowRow(Modifier.fillMaxWidth().alpha(0.7f), horizontalArrangement = Arrangement.SpaceBetween,
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
        itemVerticalAlignment = Alignment.CenterVertically) {
        Text("22KYDWN / SKYDOWN", style = SkydownSectionEyebrowTextStyle, color = scheme.onSurfaceVariant)
        TextButton(onClick = onReplayIntro,
            colors = ButtonDefaults.textButtonColors(contentColor = scheme.onSurfaceVariant),
            modifier = Modifier.heightIn(min = 48.dp).testTag("launch.replay_intro")) {
            Icon(Icons.Default.PlayCircle, contentDescription = null)
            Spacer(Modifier.width(SkydownUiTokens.stackSpacingDense))
            Text(stringResource(R.string.arrival_intro))
        }
    }
}

@Composable
private fun ArrivalDestinations(onOpenMusic: () -> Unit, onOpenVideography: () -> Unit, onOpenShop: () -> Unit) {
    BoxWithConstraints(Modifier.fillMaxWidth(), contentAlignment = Alignment.Center) {
        val compact = maxWidth >= 312.dp && LocalDensity.current.fontScale < 1.3f
        val destinations = listOf(
            Triple(R.string.tabs_music, "music", onOpenMusic),
            Triple(R.string.tabs_videos, "video", onOpenVideography),
            Triple(R.string.tabs_merch, "merch", onOpenShop),
        )
        if (compact) {
            Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed)) {
                destinations.forEach { (title, tag, open) -> ArrivalRoute(title, tag, open) }
            }
        } else {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                destinations.forEach { (title, tag, open) -> ArrivalRoute(title, tag, open) }
            }
        }
    }
}

@Composable
private fun ArrivalRoute(title: Int, tag: String, open: () -> Unit) {
    val interaction = remember { MutableInteractionSource() }
    TextButton(onClick = open, interactionSource = interaction,
        colors = ButtonDefaults.textButtonColors(contentColor = MaterialTheme.colorScheme.onSurfaceVariant),
        modifier = Modifier.heightIn(min = 48.dp).skydownPressable(interaction).testTag("launch.open.$tag")) {
        Text(stringResource(title).uppercase(), style = SkydownSectionEyebrowTextStyle, letterSpacing = 2.4.sp)
    }
}

/** Einstieg: gleiche Werte wie iOS (`SkydownEntryTokens`). */
object SkydownEntryTokens {
    const val pushDurationMillis = 260
    const val pushScale = 1.06f
    const val lightOpacity = 0.34f
    const val bloomScale = 2.4f
}
