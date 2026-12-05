package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Actual foreground history activity, never peer typing, delivery or estimated progress. */
@Composable
internal fun DirectChatHistoryActivity() {
    Row(Modifier.fillMaxWidth().semantics(mergeDescendants = true) { liveRegion = LiveRegionMode.Polite },
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill), verticalAlignment = Alignment.CenterVertically) {
        SkydownLottieAccent(SkydownLottieCue.Pending, MaterialTheme.colorScheme.primary, Modifier.size(20.dp))
        Text(stringResource(R.string.direct_chat_history_activity_updating_messages), style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.weight(1f))
    }
}
