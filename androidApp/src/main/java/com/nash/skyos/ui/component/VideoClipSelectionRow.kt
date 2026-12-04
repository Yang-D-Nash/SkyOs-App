package com.nash.skyos.ui.component

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.background
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Movie
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

internal object VideoClipSelectionTokens {
    const val iconSize = 20f
    const val horizontalInset = 12f
    const val radius = 14f
    const val selectedTint = 0.08f
    const val duration = 0.18f
}

/** Focus only: selection never owns a player or starts a stream. */
@Composable
internal fun VideoClipSelectionRow(title: String, project: String, selected: Boolean,
    identifier: String, onSelect: () -> Unit) {
    val colors = MaterialTheme.colorScheme
    val interaction = remember(identifier) { MutableInteractionSource() }
    val haptic = LocalHapticFeedback.current
    val reduceMotion = rememberSkydownReduceMotion()
    val tint by animateFloatAsState(if (selected) VideoClipSelectionTokens.selectedTint else 0f,
        animationSpec = if (reduceMotion) snap() else tween((VideoClipSelectionTokens.duration * 1000).toInt()), label = "videoSelectionTint")
    val visibleProject = project.trim().takeIf { it.isNotEmpty() && !it.equals(title.trim(), ignoreCase = true) }
    Row(Modifier.fillMaxWidth().testTag(identifier)
        .background(Brush.horizontalGradient(listOf(colors.primary.copy(alpha = tint), Color.Transparent)),
            RoundedCornerShape(VideoClipSelectionTokens.radius.dp))
        .skydownPressable(interaction)
        .selectable(selected = selected, interactionSource = interaction, indication = LocalIndication.current,
            role = Role.Button, onClick = {
                // A current row still returns to its player; only a new choice gets selection haptics.
                if (!selected) haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                onSelect()
            })
        .padding(horizontal = VideoClipSelectionTokens.horizontalInset.dp, vertical = SkydownUiTokens.stackSpacingCompact)
        .heightIn(min = 48.dp - SkydownUiTokens.stackSpacingCompact * 2),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        SkydownAnimatedIcon(if (selected) Icons.Default.CheckCircle else Icons.Default.Movie, contentDescription = null,
            tint = colors.primary, modifier = Modifier.size(VideoClipSelectionTokens.iconSize.dp))
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
            if (selected) Text(stringResource(R.string.video_selection_selected),
                style = MaterialTheme.typography.bodySmall, color = colors.onSurfaceVariant)
            Text(title, style = MaterialTheme.typography.titleMedium, color = colors.onSurface)
            visibleProject?.let { Text(it, style = MaterialTheme.typography.bodySmall, color = colors.onSurfaceVariant) }
        }
    }
}
