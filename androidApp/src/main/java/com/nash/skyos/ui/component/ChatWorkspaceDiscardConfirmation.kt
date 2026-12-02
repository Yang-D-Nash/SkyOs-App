package com.nash.skyos.ui.component

import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import com.nash.skyos.ui.model.ChatWorkspaceLeaveRequest

/** Roots consume against their latest context/draft before executing the discard. */
@Composable
fun ChatWorkspaceDiscardConfirmation(pending: ChatWorkspaceLeaveRequest?, busy: Boolean, onCancel: () -> Unit, onConfirm: () -> Unit) {
    if (pending != null) AlertDialog(onDismissRequest = onCancel,
        title = { Text("Ungespeicherten Text verwerfen?") },
        text = { Text("Der Text wurde noch nicht gesendet oder gespeichert. Beim Verwerfen geht nur dieser Entwurf verloren.") },
        confirmButton = { TextButton(onClick = onConfirm, enabled = !busy) { Text("Verwerfen und zurück") } },
        dismissButton = { TextButton(onClick = onCancel) { Text("Weiter bearbeiten") } })
}
