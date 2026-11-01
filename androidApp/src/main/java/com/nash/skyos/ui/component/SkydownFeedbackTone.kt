package com.nash.skyos.ui.component

import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.CheckCircleOutline
import androidx.compose.material.icons.filled.ErrorOutline
import androidx.compose.material.icons.filled.WarningAmber
import androidx.compose.material3.ColorScheme
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import com.nash.skyos.ui.theme.skydownAccentHighlight
import com.nash.skyos.ui.theme.skydownError
import com.nash.skyos.ui.theme.skydownSuccess
import com.nash.skyos.R

/** Presentation semantics, never a source of payment/delivery/execution truth. */
enum class SkydownFeedbackTone {
    Neutral, Success, Warning, Error;

    fun accent(scheme: ColorScheme, fallback: Color): Color = when (this) {
        Neutral -> fallback
        Success -> scheme.skydownSuccess()
        Warning -> scheme.skydownAccentHighlight()
        Error -> scheme.skydownError()
    }
    val symbol: ImageVector get() = when (this) {
        Neutral -> Icons.Default.Info
        Success -> Icons.Default.CheckCircleOutline
        Warning -> Icons.Default.WarningAmber
        Error -> Icons.Default.ErrorOutline
    }
    val descriptionResource: Int get() = when (this) {
        Neutral -> R.string.feedback_state_neutral
        Success -> R.string.feedback_state_success
        Warning -> R.string.feedback_state_warning
        Error -> R.string.feedback_state_error
    }
}
