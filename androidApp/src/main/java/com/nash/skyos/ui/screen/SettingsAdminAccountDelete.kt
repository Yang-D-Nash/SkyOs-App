package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.component.BrandActionButton
import com.skydown.shared.model.User
import kotlinx.coroutines.launch

/**
 * Owner-only removal of another account. The server runs the same cleanup as
 * self-deletion and refuses the owner account, the caller and accounts with orders.
 */
@Composable
internal fun AdminManagedUserDeleteAction(
    user: User,
    onDelete: suspend (User) -> Result<String>,
    modifier: Modifier = Modifier,
) {
    val scope = rememberCoroutineScope()
    var confirms by remember(user.id) { mutableStateOf(false) }
    var isDeleting by remember(user.id) { mutableStateOf(false) }
    var errorMessage by remember(user.id) { mutableStateOf<String?>(null) }

    Column(modifier = modifier) {
        BrandActionButton(
            text = stringResource(
                if (isDeleting) R.string.settings_user_delete_account_running else R.string.settings_user_delete_account,
            ),
            onClick = { if (!isDeleting) confirms = true },
            accent = MaterialTheme.colorScheme.error,
            modifier = Modifier.fillMaxWidth().padding(top = 14.dp),
            icon = Icons.Outlined.Delete,
            enabled = !isDeleting,
            filled = false,
            isLoading = isDeleting,
            maxLines = 1,
        )
        errorMessage?.let {
            Text(
                text = it,
                modifier = Modifier.padding(top = 10.dp),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.error,
            )
        }
    }

    if (confirms) {
        AlertDialog(
            onDismissRequest = { confirms = false },
            title = { Text(stringResource(R.string.settings_user_delete_account_confirm_title)) },
            text = { Text(stringResource(R.string.settings_user_delete_account_confirm_message, user.username, user.email)) },
            confirmButton = {
                TextButton(onClick = {
                    confirms = false
                    isDeleting = true
                    errorMessage = null
                    scope.launch {
                        val result = onDelete(user)
                        isDeleting = false
                        errorMessage = result.exceptionOrNull()?.message
                    }
                }) {
                    Text(stringResource(R.string.settings_user_delete_account), color = MaterialTheme.colorScheme.error)
                }
            },
            dismissButton = {
                TextButton(onClick = { confirms = false }) { Text(stringResource(R.string.common_cancel)) }
            },
        )
    }
}
