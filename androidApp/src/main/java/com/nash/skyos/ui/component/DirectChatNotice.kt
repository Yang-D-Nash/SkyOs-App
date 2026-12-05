package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/**
 * Premium-Audit 04.12.: ohne Kasten, Meldung im Fluss. Ein Ladefehler heißt nicht
 * „Aktion nicht bestätigt“ und trägt keinen Sende-Hinweis. Lange Meldungen bleiben
 * begrenzt scrollbar; „Details anzeigen“ folgt der Meldung in Lesereihenfolge.
 */
@Composable
fun DirectChatNotice(message: String, loadFailure: Boolean = false) {
    var expanded by remember(message) { mutableStateOf(false) }
    val title = if (loadFailure) "Chats nicht geladen" else "Aktion nicht bestätigt"
    Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp).semantics { liveRegion = LiveRegionMode.Polite },
        horizontalArrangement = Arrangement.spacedBy(10.dp)) {
        key(message) { SkydownLottieAccent(SkydownLottieCue.Attention, MaterialTheme.colorScheme.error, Modifier.size(20.dp)) }
        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text(title, style = MaterialTheme.typography.titleSmall, color = MaterialTheme.colorScheme.error,
                modifier = Modifier.semantics { heading() })
            key(message) { SelectionContainer {
                Text(message, style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurface,
                    modifier = Modifier.heightIn(max = 160.dp).verticalScroll(rememberScrollState()))
            } }
            if (!loadFailure) Text(stringResource(R.string.direct_chat_notice_check_the_explanation_before),
                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            TextButton(onClick = { expanded = true }, modifier = Modifier.heightIn(min = 48.dp),
                contentPadding = PaddingValues(horizontal = 0.dp)) { Text(stringResource(R.string.order_details_show)) }
        }
    }
    if (expanded) AlertDialog(onDismissRequest = { expanded = false }, title = { Text(title) },
        text = { SelectionContainer { Text(message, modifier = Modifier.heightIn(max = 360.dp).verticalScroll(rememberScrollState())) } },
        confirmButton = { TextButton(onClick = { expanded = false }) { Text(stringResource(R.string.auth_close)) } })
}
