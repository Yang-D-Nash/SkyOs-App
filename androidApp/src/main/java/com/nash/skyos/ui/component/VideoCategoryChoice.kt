package com.nash.skyos.ui.component

import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.background
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.ui.unit.sp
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
    // SKYDOWN Deep: slate tab — a REC-style dot marks the take, an underline the selection.
    val line = if (isSelected) accent else scheme.onSurface.copy(alpha = 0.14f)
    val fill by animateColorAsState(Color.Transparent,
        if (reduceMotion) snap() else skydownPressTween(), label = "videoCategoryLight")
    val interaction = remember { MutableInteractionSource() }
    val countDescription = stringResource(R.string.video_catalog_category_count, count)
    Surface(onClick = onSelect, color = fill, contentColor = scheme.onSurface,
        shape = RoundedCornerShape(VideoCategoryChoiceTokens.radius.dp),
        interactionSource = interaction,
        modifier = modifier.skydownPressable(interaction).drawBehind {
            val stroke = (if (isSelected) 2.dp else 1.dp).toPx()
            drawRect(line, topLeft = Offset(0f, size.height - stroke), size = Size(size.width, stroke))
        }.semantics(mergeDescendants = true) {
            selected = isSelected; stateDescription = countDescription
        }) {
        Row(Modifier.heightIn(min = VideoCategoryChoiceTokens.minimumHeight.dp)
            .padding(horizontal = VideoCategoryChoiceTokens.horizontalInset.dp, vertical = VideoCategoryChoiceTokens.verticalInset.dp),
            horizontalArrangement = Arrangement.spacedBy(VideoCategoryChoiceTokens.spacing.dp), verticalAlignment = Alignment.CenterVertically) {
            Box(Modifier.size(VideoCategoryChoiceTokens.symbolSlot.dp), contentAlignment = Alignment.Center) {
                if (isSelected) Box(Modifier.size(6.dp).background(accent, CircleShape))
            }
            Text(title.uppercase(), style = com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle, letterSpacing = 2.sp,
                color = if (isSelected) scheme.onSurface else scheme.onSurfaceVariant, modifier = Modifier.weight(1f))
            Text(count.toString(), style = com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle,
                color = scheme.onSurfaceVariant, modifier = Modifier.clearAndSetSemantics {})
        }
    }
}
