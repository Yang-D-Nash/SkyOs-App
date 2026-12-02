package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownCinemaEditorialTextStyle

/** Film first; readable work identity below, never covering provider controls. */
@Composable
internal fun VideoSceneHeading(title: String, subtitle: String) {
    val colors = MaterialTheme.colorScheme
    Column(Modifier.fillMaxWidth().testTag("video.player.work_identity"),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Video)
        Text(title.ifBlank { "YouTube" }, style = SkydownCinemaEditorialTextStyle,
            color = colors.onSurface, modifier = Modifier.semantics { heading() })
        if (subtitle.isNotBlank() && !subtitle.trim().equals(title.trim(), ignoreCase = true))
            Text(subtitle, style = SkydownBodyCaptionTextStyle, color = colors.onSurfaceVariant)
    }
}
