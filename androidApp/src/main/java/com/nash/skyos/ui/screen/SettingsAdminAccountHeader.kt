package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Bolt
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Person
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.SkydownPremiumCircularProgress
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.SkydownWorldHeaderRole
import com.nash.skyos.ui.component.SkydownWorldSectionHeader
import com.nash.skyos.ui.component.SkydownCinemaHorizon

/** Account identity and draft feedback only; no role or save decisions. */
@OptIn(ExperimentalLayoutApi::class)
@Composable
internal fun SettingsAdminAccountHeader(
    username: String,
    email: String,
    roleTitle: String,
    isCurrentUser: Boolean,
    isSaving: Boolean,
    hasPendingChanges: Boolean,
    hasSaved: Boolean,
) {
    SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Administration)
    SkydownWorldSectionHeader(
        section = "SKYDOWN / ACCOUNT",
        title = username,
        message = email,
        world = SkydownAtmosphereWorld.Administration,
        role = SkydownWorldHeaderRole.Workspace,
    ) {
        FlowRow(
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
        ) {
            SettingsBadge(text = roleTitle, icon = Icons.Default.Person, isActive = true)
            if (isCurrentUser) {
                SettingsBadge(
                    text = stringResource(R.string.settings_managed_user_you),
                    icon = Icons.Default.CheckCircle,
                    isActive = true,
                )
            }
            if (isSaving) {
                Row(
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    SkydownPremiumCircularProgress(
                        modifier = Modifier.size(16.dp),
                        accent = MaterialTheme.colorScheme.primary,
                        strokeWidth = 2.dp,
                    )
                    Text(
                        text = stringResource(R.string.settings_managed_user_saving),
                        style = MaterialTheme.typography.labelMedium,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                    )
                }
            } else if (hasPendingChanges) {
                SettingsBadge(
                    text = stringResource(R.string.settings_managed_user_draft),
                    icon = Icons.Default.Bolt,
                    isActive = false,
                )
            } else if (hasSaved) {
                SettingsBadge(
                    text = stringResource(R.string.settings_managed_user_saved),
                    icon = Icons.Default.CheckCircle,
                    isActive = true,
                )
            }
        }
    }
}
