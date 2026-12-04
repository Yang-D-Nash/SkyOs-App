package com.nash.skyos.ui.component

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.spring
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle

/** One top-level world on the SKYDOWN Deep reel. Same order and meaning as Swift `SkydownReelItem`. */
data class SkydownReelItem(val key: String, val label: String)

private val SkydownCutEasing = CubicBezierEasing(0.7f, 0f, 0.2f, 1f)
/** Snappy playhead settle: arrives fast, no slow start. Matches Swift `skydownPlayheadSpring`. */
private val SkydownReelSpring = spring<Float>(dampingRatio = 0.86f, stiffness = 520f)
private val SkydownRecRed = Color(0xFFE0302B)

/** Content height the reel occupies above the system navigation bar. */
val SkydownReelContentHeight = 72.dp

/**
 * SKYDOWN Deep navigation: a film timeline with a playhead instead of a tab dock.
 * Plain tabs for accessibility (Role.Tab, selected state); the playhead only shows where you are.
 */
@Composable
fun SkydownReelNavigation(
    items: List<SkydownReelItem>,
    selectedKey: String?,
    onSelect: (SkydownReelItem) -> Unit,
    modifier: Modifier = Modifier,
) {
    val colorScheme = MaterialTheme.colorScheme
    val reduceMotion = rememberSkydownReduceMotion()
    val index = items.indexOfFirst { it.key == selectedKey }.coerceAtLeast(0)
    // Scrub: drag the playhead along the timeline; it follows the finger, ticks per world, cuts on release.
    val haptics = LocalHapticFeedback.current
    var dragPosition by remember { mutableStateOf<Float?>(null) }
    var hoverIndex by remember { mutableStateOf<Int?>(null) }
    var rowWidth by remember { mutableStateOf(0f) }
    val settled by animateFloatAsState(
        targetValue = index.toFloat(),
        animationSpec = if (reduceMotion) snap() else SkydownReelSpring,
        label = "reelPlayhead",
    )
    val playheadScale by animateFloatAsState(
        targetValue = if (dragPosition != null && !reduceMotion) 1.25f else 1f,
        animationSpec = if (reduceMotion) snap() else SkydownReelSpring,
        label = "reelPlayheadGrab",
    )
    val currentIndex by rememberUpdatedState(index)
    val selectItem by rememberUpdatedState(onSelect)
    val focusIndex = hoverIndex ?: index
    fun indexAt(x: Float): Int = if (rowWidth <= 0f || items.isEmpty()) currentIndex
        else (x / (rowWidth / items.size)).toInt().coerceIn(0, items.size - 1)
    val scrub = Modifier.pointerInput(items) {
        detectHorizontalDragGestures(
            onDragStart = { rowWidth = size.width.toFloat() },
            onHorizontalDrag = { change, _ ->
                if (items.isEmpty() || rowWidth <= 0f) return@detectHorizontalDragGestures
                val x = change.position.x.coerceIn(0f, rowWidth)
                dragPosition = x / (rowWidth / items.size) - 0.5f
                val i = indexAt(x)
                if (i != hoverIndex) { hoverIndex = i; haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove) }
            },
            onDragEnd = {
                val target = hoverIndex
                dragPosition = null; hoverIndex = null
                if (target != null && target != currentIndex) selectItem(items[target])
            },
            onDragCancel = { dragPosition = null; hoverIndex = null },
        )
    }
    val tick = colorScheme.onSurface.copy(alpha = 0.26f)
    val head = colorScheme.onSurface
    Column(
        modifier
            .fillMaxWidth()
            .background(Brush.verticalGradient(0f to Color.Transparent, 0.22f to colorScheme.background.copy(alpha = 0.97f), 1f to colorScheme.background))
            .navigationBarsPadding()
            .padding(horizontal = 12.dp)
            .padding(top = 8.dp),
    ) {
        Box(
            Modifier
                .fillMaxWidth()
                .height(22.dp)
                .drawBehind {
                    val inset = 12.dp.toPx()
                    val step = 9.dp.toPx()
                    var x = inset
                    while (x < size.width - inset) {
                        drawLine(tick, Offset(x, 7.dp.toPx()), Offset(x, 17.dp.toPx()), strokeWidth = 1.dp.toPx())
                        x += step
                    }
                    if (items.isNotEmpty()) {
                        val cx = size.width / items.size * ((dragPosition ?: settled) + 0.5f)
                        val scale = playheadScale
                        drawLine(head, Offset(cx, 8.dp.toPx() * scale), Offset(cx, size.height * scale),
                            strokeWidth = 2.dp.toPx() * scale)
                        drawCircle(SkydownRecRed, radius = 4.dp.toPx() * scale, center = Offset(cx, 4.dp.toPx() * scale))
                    }
                },
        )
        Row(Modifier.fillMaxWidth().selectableGroup().then(scrub)) {
            items.forEachIndexed { itemIndex, item ->
                val selected = item.key == selectedKey
                val focused = itemIndex == focusIndex
                val interactionSource = remember(item.key) { MutableInteractionSource() }
                Box(
                    Modifier
                        .weight(1f)
                        .heightIn(min = 48.dp)
                        .testTag("bottomDock.${item.key}")
                        .selectable(
                            selected = selected,
                            interactionSource = interactionSource,
                            indication = null,
                            role = Role.Tab,
                            onClick = { onSelect(item) },
                        ),
                    contentAlignment = Alignment.Center,
                ) {
                    Text(
                        text = item.label.uppercase(),
                        modifier = Modifier.skydownPressable(interactionSource),
                        style = SkydownSectionEyebrowTextStyle,
                        letterSpacing = 2.sp,
                        color = if (focused) head else colorScheme.onSurface.copy(alpha = 0.6f),
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                    )
                }
            }
        }
    }
}

/**
 * Hard cut between worlds: two letterbox bars open over the new scene.
 * Skipped on first composition and with reduced motion; never intercepts touches.
 */
@Composable
fun SkydownCutTransition(trigger: Any?, modifier: Modifier = Modifier) {
    val reduceMotion = rememberSkydownReduceMotion()
    val cover = remember { Animatable(0f) }
    var lastTrigger by remember { mutableStateOf(trigger) }
    LaunchedEffect(trigger) {
        if (lastTrigger == trigger) return@LaunchedEffect
        lastTrigger = trigger
        if (reduceMotion) return@LaunchedEffect
        cover.snapTo(1f)
        cover.animateTo(0f, tween(550, easing = SkydownCutEasing))
    }
    Box(
        modifier
            .fillMaxSize()
            .drawBehind {
                // Letterbox bars (10 % each) slide out; the new scene is never fully blacked out.
                val bar = size.height * 0.10f * cover.value
                if (bar > 0f) {
                    drawRect(Color.Black, size = Size(size.width, bar))
                    drawRect(Color.Black, topLeft = Offset(0f, size.height - bar), size = Size(size.width, bar))
                }
            },
    )
}
