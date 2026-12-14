package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

@Composable
internal fun DirectChatMessageTime(time: String, copied: Boolean) {
    Text(
        text = if (copied) "Text kopiert" else time,
        style = MaterialTheme.typography.labelSmall,
        color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.75f),
        maxLines = 1,
        modifier = Modifier.semantics { if (copied) liveRegion = LiveRegionMode.Polite },
    )
}

@Composable
internal fun DirectChatSendConfirmation() {
    Icon(Icons.Default.Check, contentDescription = stringResource(R.string.chat_direct_chat_message_bubble_confirmed_by_server), modifier = Modifier.size(12.dp).semantics {
            stateDescription = "Vom Server bestätigt. Keine Zustell- oder Lesebestätigung."
        }, tint = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.75f))
}
