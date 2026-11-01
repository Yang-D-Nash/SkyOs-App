package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.CameraAlt
import androidx.compose.material.icons.filled.PermMedia
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.AlertDialog
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

data class ProfileAvatarRemovalContext(val uid: String?, val accountRevision: Long, val imageURL: String?)

@Composable
fun ProfileHeaderActions(isEditing: Boolean, canEdit: Boolean, canUpload: Boolean,
    removalContext: ProfileAvatarRemovalContext, onEdit: () -> Unit, onAvatar: () -> Unit, onGallery: () -> Unit,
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
    Surface(color = Color.Transparent, modifier = Modifier.skydownPanelSurface(
        cornerRadius = SkydownUiTokens.cardCornerRadius, appearance = SkydownPanelAppearance.Quiet)) {
        Column(Modifier.fillMaxWidth().padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            BrandActionButton(stringResource(if (isEditing) R.string.profile_action_finish else R.string.profile_action_edit),
                onEdit, MaterialTheme.colorScheme.primary, icon = if (isEditing) Icons.Default.Close else Icons.Default.Edit,
                enabled = canEdit, modifier = Modifier.fillMaxWidth())
            val largeType = LocalDensity.current.fontScale >= 1.5f
            if (largeType) Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                ProfileMediaAction(true, canUpload, onAvatar, Modifier.fillMaxWidth())
                ProfileMediaAction(false, canUpload, onGallery, Modifier.fillMaxWidth())
            } else Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                ProfileMediaAction(true, canUpload, onAvatar, Modifier.weight(1f))
                ProfileMediaAction(false, canUpload, onGallery, Modifier.weight(1f))
            }
            if (hasAvatar && onRemoveAvatar != null) TextButton(onClick = { pendingRemoval = removalContext }, enabled = canUpload) {
                Icon(Icons.Default.Delete, null, tint = MaterialTheme.colorScheme.error)
                Text(stringResource(R.string.profile_action_remove_avatar), color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun ProfileMediaAction(avatar: Boolean, enabled: Boolean, onClick: () -> Unit, modifier: Modifier) {
    BrandActionButton(stringResource(if (avatar) R.string.profile_action_avatar else R.string.profile_action_gallery),
        onClick, MaterialTheme.colorScheme.primary, modifier = modifier,
        icon = if (avatar) Icons.Default.CameraAlt else Icons.Default.PermMedia, enabled = enabled, filled = false)
}
