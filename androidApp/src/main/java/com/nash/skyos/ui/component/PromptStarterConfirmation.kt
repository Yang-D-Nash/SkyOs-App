package com.nash.skyos.ui.component

import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Replaces local text only after consent; the send callback is not part of this UI. */
@Composable
fun PromptStarterConfirmation(candidate: String?, canReplace: Boolean, onReplace: (String) -> Unit, onDismiss: () -> Unit) {
    if (candidate == null) return
    AlertDialog(onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.prompt_replace_title)) },
        text = { Text(stringResource(R.string.prompt_replace_detail)) },
        confirmButton = {
            TextButton(enabled = canReplace, onClick = { onReplace(candidate); onDismiss() }) {
                Text(stringResource(R.string.prompt_replace_confirm))
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.common_cancel)) } })
}
