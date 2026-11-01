package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownUiTokens

internal data class SettingsRoleGuideEntry(val title: String, val summary: String)

@Composable
internal fun AdminUserRoleGuideCard(
    entries: List<SettingsRoleGuideEntry>,
    modifier: Modifier = Modifier,
) {
    SkydownCard(
        modifier = modifier,
    ) {
        Text(
            text = stringResource(R.string.settings_admin_roles_guide_title),
            style = MaterialTheme.typography.titleSmall,
            fontWeight = FontWeight.SemiBold,
        )
        Column(
            modifier = Modifier.padding(top = SkydownUiTokens.stackSpacingCompact),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
        ) {
            entries.forEach { entry ->
                Column(
                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano),
                ) {
                    Text(
                        text = entry.title,
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.primary,
                    )
                    Text(
                        text = entry.summary,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                    )
                }
            }
        }
    }
}
