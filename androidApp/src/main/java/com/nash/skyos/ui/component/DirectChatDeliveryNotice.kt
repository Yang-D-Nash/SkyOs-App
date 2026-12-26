package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

@Composable
internal fun DirectChatDeliveryNotice(text: String, busy: Boolean, onRetry: () -> Unit) {
    Column(Modifier.padding(horizontal = 12.dp)) {
        Text(stringResource(R.string.chat_composer_unconfirmed), style = MaterialTheme.typography.titleSmall,
            modifier = Modifier.semantics { liveRegion = LiveRegionMode.Polite })
        Text(text, style = MaterialTheme.typography.bodySmall, maxLines = 2, overflow = TextOverflow.Ellipsis)
        TextButton(onClick = onRetry, enabled = !busy) {
            Text(stringResource(R.string.chat_composer_retry_delivery))
        }
    }
}
