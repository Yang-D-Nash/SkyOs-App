package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle

/** Local discovery first; provider handoff is secondary. No playback or navigation ownership. */
@Composable
internal fun MusicStageActions(artist: String, hasSong: Boolean,
    onOpenArtist: (() -> Unit)?, onOpenSpotify: (() -> Unit)?) {
    val colors = MaterialTheme.colorScheme
    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
        if (onOpenArtist != null) BrandActionButton(stringResource(R.string.music_entry_artist), onOpenArtist,
            colors.primary, modifier = Modifier.fillMaxWidth().testTag("music.artist.open_page.$artist"),
            icon = Icons.AutoMirrored.Filled.ArrowForward, maxLines = Int.MAX_VALUE, filled = !hasSong)
        if (onOpenSpotify != null) TextButton(onClick = onOpenSpotify,
            modifier = Modifier.fillMaxWidth().heightIn(min = SkydownActionTokens.minimumTarget)
                .testTag("music.artist.open_spotify.$artist"),
            contentPadding = PaddingValues(horizontal = SkydownActionTokens.horizontalPadding)) {
            Text(stringResource(R.string.music_journey_spotify), modifier = Modifier.weight(1f),
                style = SkydownBodyCaptionTextStyle, color = colors.onSurfaceVariant)
            Icon(Icons.AutoMirrored.Filled.OpenInNew, contentDescription = null,
                modifier = Modifier.size(SkydownActionTokens.indicatorSize), tint = colors.onSurfaceVariant)
        }
    }
}
