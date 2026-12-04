package com.nash.skyos.ui.component

import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Rückfrage für einen einzelnen Chat aus dem Verlauf (Gedrückthalten oder Papierkorb beim aktiven Chat). */
@Composable
internal fun AiConversationDeleteOneDialog(enabled: Boolean, onConfirm: () -> Unit, onDismiss: () -> Unit) {
    AlertDialog(onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.ai_sessions_delete_one_title)) },
        confirmButton = { TextButton(enabled = enabled, onClick = onConfirm) {
            Text(stringResource(R.string.ai_sessions_item_delete), color = MaterialTheme.colorScheme.error) } },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.common_cancel)) } })
}

/** Rückfrage für „Alle Chats löschen“ – im Verlauf und im „…“-Menü des KI-Chats. */
@Composable
internal fun AiConversationDeleteAllDialog(enabled: Boolean, onConfirm: () -> Unit, onDismiss: () -> Unit) {
    AlertDialog(onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.ai_sessions_delete_all_title)) },
        text = { Text(stringResource(R.string.ai_sessions_delete_all_message)) },
        confirmButton = { TextButton(enabled = enabled, onClick = onConfirm) {
            Text(stringResource(R.string.ai_sessions_item_delete), color = MaterialTheme.colorScheme.error) } },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.common_cancel)) } })
}
