package com.nash.skyos.ui.screen

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.IntrinsicSize
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.width
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.layout.onPlaced
import androidx.compose.ui.layout.positionInParent
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownHapticKind
import com.nash.skyos.ui.component.SkydownMotionTokens
import com.nash.skyos.ui.component.performSkydownHaptic
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.skydownPressable
import com.nash.skyos.ui.component.skydownTween
import com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle

/** Musik / Video als ruhige Kapitel-Reiter statt Segmentsteuerung (wie iOS `HomeMediaLaneSwitch`). */
@Composable
internal fun HomeMediaLaneSwitch(showVideo: Boolean, onSelectVideo: (Boolean) -> Unit) {
    val scheme = MaterialTheme.colorScheme
    val reduceMotion = rememberSkydownReduceMotion()
    var musicBounds by remember { mutableStateOf<Rect?>(null) }
    var videoBounds by remember { mutableStateOf<Rect?>(null) }
    val target = if (showVideo) videoBounds else musicBounds
    val indicator = if (target != null) {
        val spec = if (reduceMotion) snap<Float>() else skydownTween<Float>(SkydownMotionTokens.microInteractionMillis)
        val left = animateFloatAsState(target.left, spec, label = "laneLeft")
        val width = animateFloatAsState(target.width, spec, label = "laneWidth")
        Modifier.drawBehind {
            val height = 2.dp.toPx()
            drawRoundRect(scheme.onSurface, topLeft = Offset(left.value, size.height - height),
                size = Size(width.value, height), cornerRadius = CornerRadius(height / 2f))
        }
    } else Modifier
    Row(
        Modifier.fillMaxWidth().testTag("home.media.selection").drawBehind {
            val height = 1.dp.toPx()
            drawLine(scheme.onSurface.copy(alpha = 0.10f), Offset(0f, size.height - height / 2f),
                Offset(size.width, size.height - height / 2f), strokeWidth = height)
        }.then(indicator),
        horizontalArrangement = Arrangement.spacedBy(28.dp),
    ) {
        LaneTab(stringResource(R.string.home_utility_music), selected = !showVideo,
            onPlaced = { musicBounds = it }) { onSelectVideo(false) }
        LaneTab(stringResource(R.string.home_utility_videos), selected = showVideo,
            onPlaced = { videoBounds = it }) { onSelectVideo(true) }
    }
}

@Composable
private fun LaneTab(title: String, selected: Boolean, onPlaced: (Rect) -> Unit, onClick: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    val view = LocalView.current
    val interaction = remember { MutableInteractionSource() }
    Column(
        Modifier.width(IntrinsicSize.Max).heightIn(min = 48.dp).onPlaced { coordinates ->
            val origin = coordinates.positionInParent()
            onPlaced(Rect(origin, Size(coordinates.size.width.toFloat(), coordinates.size.height.toFloat())))
        }.skydownPressable(interaction)
            .clickable(interactionSource = interaction, indication = null, role = Role.Tab) {
                if (!selected) { view.performSkydownHaptic(SkydownHapticKind.Selection); onClick() }
            }
            .semantics { this.selected = selected },
        verticalArrangement = Arrangement.Bottom,
    ) {
        Text(title.uppercase(), style = SkydownSectionEyebrowTextStyle, letterSpacing = 2.4.sp,
            color = if (selected) scheme.onSurface else scheme.onSurfaceVariant)
        Box(Modifier.height(12.dp))
    }
}
