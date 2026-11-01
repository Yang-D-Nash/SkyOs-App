package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.animation.animateContentSize
import androidx.compose.animation.core.tween
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.HourglassEmpty
import androidx.compose.material.icons.filled.WifiOff
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/** No provider calls, percent fiction or minimum waiting time. */
@Composable
fun DirectChatConnectionStatus(loading: Boolean, detail: String? = null, onRetry: (() -> Unit)? = null) {
    val reduceMotion = rememberSkydownReduceMotion()
    Column(Modifier.fillMaxWidth().heightIn(min = 48.dp)
        .then(if (reduceMotion) Modifier else Modifier.animateContentSize(tween(SkydownMotionTokens.statusEnterDurationMillis)))
        .semantics { liveRegion = LiveRegionMode.Polite }.testTag("chat.connection.status"),
        verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Row(Modifier.heightIn(min = 48.dp), horizontalArrangement = Arrangement.spacedBy(10.dp), verticalAlignment = Alignment.CenterVertically) {
            if (loading && !reduceMotion) CircularProgressIndicator(Modifier.size(20.dp).clearAndSetSemantics {},
                color = MaterialTheme.colorScheme.primary, strokeWidth = 2.dp)
            else Icon(if (loading) Icons.Default.HourglassEmpty else Icons.Default.WifiOff, null, modifier = Modifier.size(20.dp))
            Text(stringResource(if (loading) R.string.chat_connection_connecting else R.string.chat_connection_unavailable),
                style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurface)
        }
        detail?.takeIf { it.isNotEmpty() }?.let { Text(it, style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant) }
        if (!loading && onRetry != null) TextButton(onClick = onRetry) { Text(stringResource(R.string.common_retry)) }
    }
}
