package com.nash.skyos.ui.screen

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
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
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.TransformOrigin
import androidx.compose.ui.graphics.graphicsLayer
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
import com.nash.skyos.ui.component.performSkydownHaptic
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.skydownPressable
import com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle

/** Musik / Video als ruhige Kapitel-Reiter statt Segmentsteuerung (wie iOS `HomeMediaLaneSwitch`). */
@Composable
internal fun HomeMediaLaneSwitch(showVideo: Boolean, onSelectVideo: (Boolean) -> Unit) {
    val scheme = MaterialTheme.colorScheme
    Row(
        Modifier.fillMaxWidth().testTag("home.media.selection").drawBehind {
            drawLine(scheme.onSurface.copy(alpha = 0.10f), Offset(0f, size.height - 0.5f),
                Offset(size.width, size.height - 0.5f), strokeWidth = 1.dp.toPx())
        },
        horizontalArrangement = Arrangement.spacedBy(28.dp),
    ) {
        LaneTab(stringResource(R.string.home_utility_music), selected = !showVideo) { onSelectVideo(false) }
        LaneTab(stringResource(R.string.home_utility_videos), selected = showVideo) { onSelectVideo(true) }
    }
}

@Composable
private fun LaneTab(title: String, selected: Boolean, onClick: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    val reduceMotion = rememberSkydownReduceMotion()
    val view = LocalView.current
    val interaction = remember { MutableInteractionSource() }
    val line by animateFloatAsState(if (selected) 1f else 0f,
        if (reduceMotion) snap() else spring(dampingRatio = 0.82f, stiffness = 385f), label = "laneLine")
    Column(
        Modifier.width(IntrinsicSize.Max).heightIn(min = 48.dp).skydownPressable(interaction)
            .clickable(interactionSource = interaction, indication = null, role = Role.Tab) {
                if (!selected) { view.performSkydownHaptic(SkydownHapticKind.Selection); onClick() }
            }
            .semantics { this.selected = selected },
        verticalArrangement = Arrangement.Bottom,
    ) {
        Text(title.uppercase(), style = SkydownSectionEyebrowTextStyle, letterSpacing = 2.4.sp,
            color = if (selected) scheme.onSurface else scheme.onSurfaceVariant)
        Box(Modifier.height(10.dp))
        Box(Modifier.fillMaxWidth().height(2.dp).graphicsLayer {
            scaleX = line
            transformOrigin = TransformOrigin(0f, 0.5f)
        }.background(scheme.onSurface, CircleShape))
    }
}
