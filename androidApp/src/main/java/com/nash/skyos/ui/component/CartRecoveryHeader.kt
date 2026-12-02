package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.History
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownSectionHeadlineTextStyle

/** Recovery copy and local activity only; no provider/status decision or automatic action. */
@Composable
internal fun CartRecoveryHeader(title: String, message: String, hint: String?, busy: Boolean) {
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
            if (busy) SkydownLottieAccent(SkydownLottieCue.Pending, MaterialTheme.colorScheme.primary,
                Modifier.size(SkydownActionTokens.indicatorSize), active = busy)
            else Icon(Icons.Default.History, contentDescription = null, tint = MaterialTheme.colorScheme.primary,
                modifier = Modifier.size(SkydownActionTokens.indicatorSize))
            Text(title, style = SkydownSectionHeadlineTextStyle, modifier = Modifier.weight(1f).semantics { heading() })
        }
        Text(message, style = MaterialTheme.typography.bodyLarge)
        if (!hint.isNullOrEmpty()) Text(hint, style = SkydownBodyCaptionTextStyle,
            color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}
