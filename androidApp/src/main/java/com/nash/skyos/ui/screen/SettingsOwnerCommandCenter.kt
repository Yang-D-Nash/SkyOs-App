package com.nash.skyos.ui.screen

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.CreditCard
import androidx.compose.material.icons.filled.Bolt
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Palette
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownUiTokens

@Composable
internal fun OwnerCommandCenterCard(
    isOwner: Boolean,
    paymentStatus: String,
    userStatus: String,
    headerStatus: String,
    aiStatus: String,
    onOpenUsers: () -> Unit,
    onOpenPayments: () -> Unit,
    onOpenHeaders: () -> Unit,
    onOpenAi: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Box(
        modifier = modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.elevatedPanelRadius))
            .background(
                Brush.linearGradient(
                    listOf(
                        MaterialTheme.colorScheme.surface,
                        MaterialTheme.colorScheme.primary.copy(alpha = 0.12f),
                        MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.48f),
                    ),
                ),
            )
            .padding(SkydownUiTokens.cardPadding),
    ) {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.Top,
            ) {
                Column(
                    modifier = Modifier.weight(1f),
                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano),
                ) {
                    Text(
                        text = if (isOwner) {
                            stringResource(R.string.settings_owner_command_title)
                        } else {
                            stringResource(R.string.settings_owner_command_title_locked)
                        },
                        style = MaterialTheme.typography.titleSmall,
                        fontWeight = FontWeight.SemiBold,
                    )
                    Text(
                        text = if (isOwner) {
                            stringResource(R.string.settings_owner_command_subtitle)
                        } else {
                            stringResource(R.string.settings_owner_command_subtitle_locked)
                        },
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f),
                    )
                }

                SettingsBadge(
                    text = if (isOwner) {
                        stringResource(R.string.settings_owner_command_badge_active)
                    } else {
                        stringResource(R.string.settings_owner_command_badge_locked)
                    },
                    icon = if (isOwner) Icons.Default.CheckCircle else Icons.Default.Lock,
                    isActive = isOwner,
                )
            }

            Row(
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
                modifier = Modifier.fillMaxWidth(),
            ) {
                OwnerCommandSignalButton(
                    title = stringResource(R.string.settings_owner_signal_roles),
                    detail = userStatus,
                    icon = Icons.Default.Person,
                    enabled = isOwner,
                    onClick = onOpenUsers,
                    modifier = Modifier.weight(1f),
                )
                OwnerCommandSignalButton(
                    title = stringResource(R.string.settings_owner_signal_payments),
                    detail = paymentStatus,
                    icon = Icons.Default.CreditCard,
                    enabled = isOwner,
                    onClick = onOpenPayments,
                    modifier = Modifier.weight(1f),
                )
            }
            Row(
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
                modifier = Modifier.fillMaxWidth(),
            ) {
                OwnerCommandSignalButton(
                    title = stringResource(R.string.settings_owner_signal_headers),
                    detail = headerStatus,
                    icon = Icons.Default.Palette,
                    enabled = isOwner,
                    onClick = onOpenHeaders,
                    modifier = Modifier.weight(1f),
                )
                OwnerCommandSignalButton(
                    title = stringResource(R.string.settings_owner_signal_ai_safety),
                    detail = aiStatus,
                    icon = Icons.Default.Bolt,
                    enabled = isOwner,
                    onClick = onOpenAi,
                    modifier = Modifier.weight(1f),
                )
            }
        }
    }
}

@Composable
private fun OwnerCommandSignalButton(
    title: String,
    detail: String,
    icon: ImageVector,
    enabled: Boolean,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier
            .clip(RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .background(MaterialTheme.colorScheme.surface.copy(alpha = if (enabled) 0.9f else 0.46f))
            .clickable(
                enabled = enabled,
                role = Role.Button,
                onClick = onClick,
            )
            .padding(14.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingSnug),
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                modifier = Modifier.size(18.dp),
                tint = MaterialTheme.colorScheme.primary,
            )
            Icon(
                imageVector = Icons.AutoMirrored.Filled.ArrowForward,
                contentDescription = null,
                modifier = Modifier.size(16.dp),
                tint = MaterialTheme.colorScheme.onSurface.copy(alpha = if (enabled) 0.62f else 0.24f),
            )
        }
        Text(
            text = title,
            style = MaterialTheme.typography.labelLarge,
            fontWeight = FontWeight.SemiBold,
        )
        Text(
            text = detail,
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f),
        )
    }
}
