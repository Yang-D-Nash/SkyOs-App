package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle

/** Loaded metadata only; guidance never changes selection or reports a remote total. */
@Composable
internal fun VideoCatalogSummary(resultCount: Int, loadedCount: Int, filtered: Boolean, onReset: () -> Unit) {
    val colors = MaterialTheme.colorScheme
    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
        Text(stringResource(R.string.video_catalog_result_summary, resultCount, loadedCount),
            style = MaterialTheme.typography.labelLarge, color = colors.onSurface)
        Text(stringResource(if (filtered) R.string.video_catalog_filtered_hint else R.string.video_catalog_browse_hint),
            style = SkydownBodyCaptionTextStyle, color = colors.onSurfaceVariant)
        if (filtered) TextButton(onClick = onReset, modifier = Modifier.heightIn(min = 48.dp)
            .align(Alignment.Start).testTag("video.catalog.reset")) {
            Text(stringResource(R.string.media_catalog_reset))
        }
    }
}
