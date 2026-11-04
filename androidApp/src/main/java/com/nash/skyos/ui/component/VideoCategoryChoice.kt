package com.nash.skyos.ui.component

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.snap
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.RadioButtonUnchecked
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.skydownIsDarkPalette

internal object VideoCategoryChoiceTokens {
    const val columnMinimum = 145f
    const val spacing = 8f
    const val minimumHeight = 48f
    const val radius = 12f
    const val horizontalInset = 12f
    const val verticalInset = 10f
    const val symbolSlot = 16f
}

/** A category selection, not playback or a count of remote search results. */
@Composable
internal fun VideoCategoryChoice(title: String, count: Int, isSelected: Boolean,
    onSelect: () -> Unit, modifier: Modifier = Modifier) {
    val scheme = MaterialTheme.colorScheme
    val accent = SkydownAtmosphereWorld.Video.palette(scheme.skydownIsDarkPalette()).key
    val reduceMotion = rememberSkydownReduceMotion()
    val fill by animateColorAsState(accent.copy(alpha = if (isSelected) 0.14f else 0.025f),
        if (reduceMotion) snap() else skydownPressTween(), label = "videoCategoryLight")
    val interaction = remember { MutableInteractionSource() }
    val countDescription = stringResource(R.string.video_catalog_category_count, count)
    Surface(onClick = onSelect, color = fill, contentColor = scheme.onSurface,
        shape = RoundedCornerShape(VideoCategoryChoiceTokens.radius.dp),
        border = BorderStroke(1.dp, accent.copy(alpha = if (isSelected) 0.8f else 0.18f)),
        interactionSource = interaction,
        modifier = modifier.skydownPressable(interaction).semantics(mergeDescendants = true) {
            selected = isSelected; stateDescription = countDescription
        }) {
        Row(Modifier.heightIn(min = VideoCategoryChoiceTokens.minimumHeight.dp)
            .padding(horizontal = VideoCategoryChoiceTokens.horizontalInset.dp, vertical = VideoCategoryChoiceTokens.verticalInset.dp),
            horizontalArrangement = Arrangement.spacedBy(VideoCategoryChoiceTokens.spacing.dp), verticalAlignment = Alignment.CenterVertically) {
            Icon(if (isSelected) Icons.Default.CheckCircle else Icons.Default.RadioButtonUnchecked, null,
                Modifier.size(VideoCategoryChoiceTokens.symbolSlot.dp))
            Text(title, style = MaterialTheme.typography.labelLarge, modifier = Modifier.weight(1f))
            Text(count.toString(), style = SkydownBodyCaptionTextStyle, modifier = Modifier.clearAndSetSemantics {})
        }
    }
}
