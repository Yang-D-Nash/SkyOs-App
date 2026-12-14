package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Column
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

@Composable
internal fun DirectChatModerationDialog(selected: String, reason: String, busy: Boolean,
    onReason: (String) -> Unit, onConfirm: () -> Unit, onDismiss: () -> Unit) {
    AlertDialog(onDismissRequest = onDismiss, title = { Text(if (selected == "report") "Melden und blockieren" else "Kontakt blockieren?") }, text = {
        Column { Text(if (selected == "report") "Dein Grund und bis zu fünf letzte Nachrichten werden zur Prüfung übermittelt." else "Weitere Nachrichten werden gesperrt. Entsperren ist derzeit nicht verfügbar.")
            if (selected == "report") OutlinedTextField(reason, onReason, label = { Text(stringResource(R.string.direct_chat_reason_for_report)) }) }
    }, confirmButton = { TextButton(onClick = onConfirm,
        enabled = !busy && (selected != "report" || (reason.isNotBlank() && reason.length <= 500))) { Text(stringResource(R.string.shop_admin_confirm_action)) } },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.video_action_cancel)) } })
}
