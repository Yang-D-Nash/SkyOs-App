package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

@Composable
internal fun SettingsAdminCapabilities(
    canManageMusicCatalog: Boolean,
    canManageVideoCatalog: Boolean,
    canModerateProfiles: Boolean,
    onMusicChange: (Boolean) -> Unit,
    onVideoChange: (Boolean) -> Unit,
    onProfilesChange: (Boolean) -> Unit,
    enabled: Boolean = true,
) {
    Text(
        text = stringResource(R.string.settings_managed_user_assigned_features),
        modifier = Modifier.padding(top = 14.dp),
        style = MaterialTheme.typography.labelLarge,
        fontWeight = FontWeight.SemiBold,
    )

    SettingsToggleRow(
        title = stringResource(R.string.settings_subadmin_music_title),
        body = stringResource(R.string.settings_subadmin_music_body),
        checked = canManageMusicCatalog,
        onCheckedChange = onMusicChange,
        enabled = enabled,
        modifier = Modifier.padding(top = 10.dp),
    )
    SettingsToggleRow(
        title = stringResource(R.string.settings_subadmin_video_title),
        body = stringResource(R.string.settings_subadmin_video_body),
        checked = canManageVideoCatalog,
        onCheckedChange = onVideoChange,
        enabled = enabled,
        modifier = Modifier.padding(top = 10.dp),
    )
    SettingsToggleRow(
        title = stringResource(R.string.settings_subadmin_profile_title),
        body = stringResource(R.string.settings_subadmin_profile_body),
        checked = canModerateProfiles,
        onCheckedChange = onProfilesChange,
        enabled = enabled,
        modifier = Modifier.padding(top = 10.dp),
    )
}
