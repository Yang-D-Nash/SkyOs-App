package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import kotlinx.coroutines.delay
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.theme.skydownCardBackground
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** This app's subscription only; never the peer's presence or message delivery. */
@Composable
internal fun DirectChatLiveStatus(connected: Boolean, error: String?, onReconnect: () -> Unit) {
    // A quick reconnect (cached rows first, server confirmation a moment later) must not flash a status bar.
    var slow by remember { mutableStateOf(false) }
    LaunchedEffect(connected) { slow = false; if (!connected) { delay(1500); slow = true } }
    if (connected && error == null) return
    if (error == null && !slow) return
    val scheme = MaterialTheme.colorScheme
    val label: @Composable () -> Unit = {
        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.Top,
            horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            when {
                error != null -> SkydownLottieAccent(SkydownLottieCue.Attention, scheme.error, Modifier.size(20.dp))
                else -> SkydownLottieAccent(SkydownLottieCue.Pending, scheme.primary, Modifier.size(20.dp))
            }
            val title = error ?: "Verbindung wird hergestellt …"
            Text(title, style = MaterialTheme.typography.bodySmall,
                color = if (error == null) scheme.onSurfaceVariant else scheme.error,
                modifier = Modifier.weight(1f).semantics {
                    contentDescription = "$title. Status der App-Verbindung, nicht der Online-Status deines Kontakts."
                })
        }
    }
    val retry: @Composable () -> Unit = {
        if (error != null) TextButton(onClick = onReconnect,
            modifier = Modifier.heightIn(min = 48.dp)) { Text(stringResource(R.string.settings_payments_action_connect)) }
    }
    Surface(color = scheme.skydownCardBackground().copy(alpha = 0.94f)) {
        if (LocalDensity.current.fontScale >= 1.5f) {
            Column(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 4.dp),
                verticalArrangement = Arrangement.spacedBy(4.dp)) { label(); retry() }
        } else Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 4.dp),
            verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Column(Modifier.weight(1f)) { label() }; retry()
        }
    }
}
