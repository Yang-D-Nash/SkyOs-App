package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.theme.skydownAccent

internal enum class PaymentProviderKind {
    Stripe,
    PayPal,
    Klarna,
}

@Composable
internal fun PaymentProviderAdminCard(
    title: String,
    providerKind: PaymentProviderKind,
    connected: Boolean,
    enabledInCheckout: Boolean,
    accountHint: String,
    accountHintLabel: String,
    accountHintPlaceholder: String,
    onAccountHintChange: (String) -> Unit,
    onSaveConnection: () -> Unit,
    onDisconnect: (() -> Unit)?,
    onToggleEnabled: (Boolean) -> Unit,
    modifier: Modifier = Modifier,
) {
    SkydownCard(
        modifier = modifier,
    ) {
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
                    text = title,
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.SemiBold,
                )
                Text(
                    text = when (providerKind) {
                        PaymentProviderKind.PayPal -> if (connected) {
                            stringResource(R.string.settings_payments_status_paypal_saved)
                        } else {
                            stringResource(R.string.settings_payments_status_paypal_missing)
                        }
                        else -> if (connected) {
                            stringResource(R.string.settings_payments_status_connected)
                        } else {
                            stringResource(R.string.settings_payments_status_disconnected)
                        }
                    },
                    color = if (connected) {
                        MaterialTheme.colorScheme.primary
                    } else {
                        MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f)
                    },
                )
            }
            SettingsBadge(
                text = if (enabledInCheckout) {
                    stringResource(R.string.settings_payments_checkout_visible_badge)
                } else {
                    stringResource(R.string.settings_payments_checkout_hidden_badge)
                },
                icon = Icons.Default.CheckCircle,
                isActive = enabledInCheckout,
            )
        }

        PremiumSettingsTextField(
            value = accountHint,
            onValueChange = onAccountHintChange,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 12.dp),
            label = { Text(accountHintLabel) },
            placeholder = { Text(accountHintPlaceholder) },
            singleLine = true,
        )

        SettingsToggleRow(
            title = stringResource(R.string.settings_payments_show_in_checkout),
            body = stringResource(R.string.settings_payments_show_in_checkout_stripe_body),
            checked = enabledInCheckout,
            onCheckedChange = onToggleEnabled,
            modifier = Modifier.padding(top = 12.dp),
            enabled = connected,
        )

        Row(
            modifier = Modifier.padding(top = 12.dp),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
        ) {
            val connectLabel = when (providerKind) {
                PaymentProviderKind.PayPal -> if (connected) {
                    stringResource(R.string.settings_payments_action_update_paypal)
                } else {
                    stringResource(R.string.settings_payments_action_save_paypal)
                }
                else -> if (connected) {
                    stringResource(R.string.settings_payments_action_update_connection)
                } else {
                    stringResource(R.string.settings_payments_action_connect)
                }
            }
            BrandActionButton(
                text = connectLabel,
                onClick = onSaveConnection,
                accent = MaterialTheme.colorScheme.skydownAccent(),
                compact = true,
            )
            onDisconnect?.let { disconnect ->
                val disconnectLabel = if (providerKind == PaymentProviderKind.PayPal) {
                    stringResource(R.string.settings_payments_action_remove_paypal)
                } else {
                    stringResource(R.string.settings_payments_action_disconnect)
                }
                BrandActionButton(
                    text = disconnectLabel,
                    onClick = disconnect,
                    accent = MaterialTheme.colorScheme.skydownAccent(),
                    filled = false,
                    compact = true,
                )
            }
        }
    }
}
