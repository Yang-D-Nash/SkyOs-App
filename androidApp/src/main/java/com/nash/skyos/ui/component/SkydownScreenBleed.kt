package com.nash.skyos.ui.component

import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.layout

/** SKYDOWN Deep: a photograph bleeds to the screen edges instead of sitting in the content inset. */
internal fun Modifier.skydownWorldPhotoBleed(): Modifier = layout { measurable, constraints ->
    if (!constraints.hasBoundedWidth) {
        val child = measurable.measure(constraints)
        layout(child.width, child.height) { child.placeRelative(0, 0) }
    } else {
        val inset = SkydownUiTokens.screenHorizontalPadding.roundToPx()
        val child = measurable.measure(constraints.copy(
            minWidth = constraints.maxWidth + inset * 2, maxWidth = constraints.maxWidth + inset * 2))
        layout(constraints.maxWidth, child.height) { child.placeRelative(-inset, 0) }
    }
}
