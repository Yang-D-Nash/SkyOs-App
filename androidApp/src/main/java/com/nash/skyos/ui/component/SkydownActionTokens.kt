package com.nash.skyos.ui.component

import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.ui.model.SkydownActionPhase

/** Paired with iOS SkydownActionTokens; no timers, listeners or request authority. */
object SkydownActionTokens {
    /** Sichtbarer Druck-Zustand (wie iOS): Aufleuchten im Dunkeln, leichtes Abdunkeln im Hellen. */
    const val pressedLightDark = 0.10f
    const val pressedLightLight = 0.05f
    val minimumTarget = 48.dp
    val indicatorSize = 20.dp
    val contentSpacing = 8.dp
    val horizontalPadding = 14.dp
    val cornerRadius = 22.dp
    val standardVerticalPadding = 14.dp
    val labelSize = 17.sp
    const val pressedScale = 0.965f
    val pressedTravel = 0.8.dp
    val restingElevation = 6.dp
    val pressedElevation = 1.dp

    fun labelUsesWhite(red: Float, green: Float, blue: Float): Boolean =
        SkydownActionPhase.labelUsesWhite(red, green, blue)
}
