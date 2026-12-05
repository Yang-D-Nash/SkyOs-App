package com.nash.skyos.ui.component

import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import com.nash.skyos.ui.model.ChatWorkspaceLeaveRequest
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Roots consume against their latest context/draft before executing the discard. */
@Composable
fun ChatWorkspaceDiscardConfirmation(pending: ChatWorkspaceLeaveRequest?, busy: Boolean, onCancel: () -> Unit, onConfirm: () -> Unit) {
    if (pending != null) AlertDialog(onDismissRequest = onCancel,
        title = { Text(stringResource(R.string.chat_workspace_discard_confirmation_discard_unsaved_text)) },
        text = { Text(stringResource(R.string.chat_workspace_discard_confirmation_the_text_hasn_t)) },
        confirmButton = { TextButton(onClick = onConfirm, enabled = !busy) { Text(stringResource(R.string.chat_workspace_discard_confirmation_discard_and_go_back)) } },
        dismissButton = { TextButton(onClick = onCancel) { Text(stringResource(R.string.project_draft_keep)) } })
}
