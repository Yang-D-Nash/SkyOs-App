package com.nash.skyos.ui.screen

import androidx.annotation.StringRes
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CreditCard
import androidx.compose.material.icons.filled.Bolt
import androidx.compose.material.icons.filled.LibraryMusic
import androidx.compose.material.icons.filled.LocalShipping
import androidx.compose.material.icons.filled.Palette
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownPremiumIconSurface
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.skydownPanelSurface

internal enum class AdminWorkspaceSection(
    @param:StringRes val titleRes: Int,
    @param:StringRes val subtitleRes: Int,
    val icon: ImageVector,
) {
    Payments(
        titleRes = R.string.settings_admin_ws_payments_title,
        subtitleRes = R.string.settings_admin_ws_payments_subtitle,
        icon = Icons.Default.CreditCard,
    ),
    Users(
        titleRes = R.string.settings_admin_ws_users_title,
        subtitleRes = R.string.settings_admin_ws_users_subtitle,
        icon = Icons.Default.Person,
    ),
    Artists(
        titleRes = R.string.settings_admin_ws_artists_title,
        subtitleRes = R.string.settings_admin_ws_artists_subtitle,
        icon = Icons.Default.LibraryMusic,
    ),
    Headers(
        titleRes = R.string.settings_admin_ws_headers_title,
        subtitleRes = R.string.settings_admin_ws_headers_subtitle,
        icon = Icons.Default.Palette,
    ),
    Commerce(
        titleRes = R.string.settings_admin_ws_commerce_title,
        subtitleRes = R.string.settings_admin_ws_commerce_subtitle,
        icon = Icons.Default.LocalShipping,
    ),
    Visuals(
        titleRes = R.string.settings_admin_ws_visuals_title,
        subtitleRes = R.string.settings_admin_ws_visuals_subtitle,
        icon = Icons.Default.Palette,
    ),
    Automation(
        titleRes = R.string.settings_admin_ws_automation_title,
        subtitleRes = R.string.settings_admin_ws_automation_subtitle,
        icon = Icons.Default.Bolt,
    ),
    AiPrompts(
        titleRes = R.string.settings_admin_ws_ai_prompts_title,
        subtitleRes = R.string.settings_admin_ws_ai_prompts_subtitle,
        icon = Icons.Default.Settings,
    ),
    MembershipOps(
        titleRes = R.string.settings_admin_ws_membership_title,
        subtitleRes = R.string.settings_admin_ws_membership_subtitle,
        icon = Icons.Default.Bolt,
    ),

    ;

    companion object {
        fun fromSavedKey(key: String): AdminWorkspaceSection {
            return when (key) {
                "Overview" -> Users
                else -> entries.firstOrNull { it.name == key } ?: Users
            }
        }
    }
}

@Composable
internal fun AdminCommandPanel(
    title: String,
    body: String,
    modifier: Modifier = Modifier,
    icon: ImageVector = Icons.Filled.Settings,
    accent: Color = MaterialTheme.colorScheme.primary,
    content: @Composable () -> Unit,
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .skydownPanelSurface(
                accent = accent,
                cornerRadius = SkydownUiTokens.cardCornerRadius,
                shadowRadius = SkydownUiTokens.elevationPanel,
                shadowYOffset = SkydownUiTokens.panelShadowYOffset,
            )
            .padding(SkydownUiTokens.panelPadding),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed),
    ) {
        Row(
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
            verticalAlignment = Alignment.Top,
        ) {
            SkydownPremiumIconSurface(accent = accent) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    modifier = Modifier.size(SkydownUiTokens.stateIconContentSize),
                )
            }
            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano),
            ) {
                Text(
                    text = title,
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.SemiBold,
                    color = MaterialTheme.colorScheme.onSurface,
                )
                Text(
                    text = body,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                )
            }
        }

        Column(
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
            content = { content() },
        )
    }
}

@Composable
internal fun AdminWorkspaceSummaryCard(
    section: AdminWorkspaceSection,
    modifier: Modifier = Modifier,
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .skydownPanelSurface(
                accent = MaterialTheme.colorScheme.primary,
                cornerRadius = SkydownUiTokens.messageBubbleRadius,
                shadowRadius = SkydownUiTokens.elevationRaised,
                shadowYOffset = SkydownUiTokens.stackSpacingTick,
            )
            .padding(
                horizontal = SkydownUiTokens.cardPadding,
                vertical = SkydownUiTokens.stackSpacingCompact,
            ),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
        verticalAlignment = Alignment.Top,
    ) {
        Icon(
            imageVector = section.icon,
            contentDescription = null,
            tint = MaterialTheme.colorScheme.primary,
            modifier = Modifier.size(20.dp),
        )
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense)) {
            Text(
                text = stringResource(section.titleRes),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.SemiBold,
            )
            Text(
                text = stringResource(section.subtitleRes),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
            )
        }
    }
}
