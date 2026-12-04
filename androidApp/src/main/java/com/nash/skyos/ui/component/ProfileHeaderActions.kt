package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.CameraAlt
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.AlertDialog
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

data class ProfileAvatarRemovalContext(val uid: String?, val accountRevision: Long, val imageURL: String?)

@Composable
fun ProfileHeaderActions(isEditing: Boolean, canEdit: Boolean, canUpload: Boolean,
    removalContext: ProfileAvatarRemovalContext, onEdit: () -> Unit, onAvatar: () -> Unit,
    onRemoveAvatar: ((ProfileAvatarRemovalContext) -> Unit)?) {
    val hasAvatar = !removalContext.imageURL.isNullOrBlank()
    var pendingRemoval by remember(removalContext, canUpload, onRemoveAvatar != null) { mutableStateOf<ProfileAvatarRemovalContext?>(null) }
    pendingRemoval?.let { pending ->
        AlertDialog(onDismissRequest = { pendingRemoval = null },
            title = { Text(stringResource(R.string.profile_action_remove_avatar)) },
            text = { Text(stringResource(R.string.profile_action_remove_avatar_detail)) },
            confirmButton = { TextButton(onClick = {
                pendingRemoval = null
                if (canUpload && hasAvatar && pending == removalContext) onRemoveAvatar?.invoke(pending)
            }, enabled = canUpload && hasAvatar) { Text(stringResource(R.string.profile_action_remove_avatar), color = MaterialTheme.colorScheme.error) } },
            dismissButton = { TextButton(onClick = { pendingRemoval = null }) { Text(stringResource(R.string.common_cancel)) } })
    }
    // Premium-Audit 04.12.: ohne Box, Bearbeiten und Profilbild nebeneinander (wie iOS); „Bild hinzufügen“ nur an der Galerie.
    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(10.dp)) {
        val edit = @Composable { modifier: Modifier ->
            BrandActionButton(stringResource(if (isEditing) R.string.profile_action_finish else R.string.profile_action_edit),
                onEdit, MaterialTheme.colorScheme.primary, icon = if (isEditing) Icons.Default.Close else Icons.Default.Edit,
                enabled = canEdit, modifier = modifier)
        }
        val avatar = @Composable { modifier: Modifier ->
            BrandActionButton(stringResource(R.string.profile_action_avatar), onAvatar, MaterialTheme.colorScheme.primary,
                modifier = modifier, icon = Icons.Default.CameraAlt, enabled = canUpload, filled = false)
        }
        if (LocalDensity.current.fontScale >= 1.5f) {
            edit(Modifier.fillMaxWidth()); avatar(Modifier.fillMaxWidth())
        } else Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            edit(Modifier.weight(1f)); avatar(Modifier.weight(1f))
        }
        if (hasAvatar && onRemoveAvatar != null) TextButton(onClick = { pendingRemoval = removalContext }, enabled = canUpload) {
            Icon(Icons.Default.Delete, null, tint = MaterialTheme.colorScheme.error)
            Text(stringResource(R.string.profile_action_remove_avatar), color = MaterialTheme.colorScheme.error)
        }
    }
}
