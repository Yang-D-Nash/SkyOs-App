package com.nash.skyos.ui.screen

import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.layout
import androidx.compose.ui.unit.dp

/**
 * Premium-Audit 04.12.: Das Foto reicht unter Statusleiste und transparente obere Leiste (wie Apple Music/Netflix),
 * statt unter einer flachen Fläche zu beginnen. Text bleibt an seinem Platz. iOS: HomeOpeningSceneTokens.topBleed.
 */
internal fun Modifier.homeTopBleed(): Modifier = layout { measurable, constraints ->
    val bleed = HomeOpeningSceneTokens.topBleedDp.dp.roundToPx()
    if (!constraints.hasBoundedHeight) {
        val child = measurable.measure(constraints)
        layout(child.width, child.height) { child.placeRelative(0, 0) }
    } else {
        val child = measurable.measure(constraints.copy(minHeight = constraints.minHeight + bleed,
            maxHeight = constraints.maxHeight + bleed))
        layout(constraints.maxWidth, constraints.maxHeight) { child.placeRelative(0, -bleed) }
    }
}
