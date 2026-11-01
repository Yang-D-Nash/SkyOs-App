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
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.theme.skydownAccent

@Composable
internal fun StripeBackendSecretsAdminCard(
    status: com.nash.skyos.data.StripeBackendSecretsStatus,
    stripeSecretKey: String,
    stripeWebhookSecret: String,
    onStripeSecretKeyChange: (String) -> Unit,
    onStripeWebhookSecretChange: (String) -> Unit,
    onSave: () -> Unit,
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
                    text = stringResource(R.string.settings_payments_stripe_heading),
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.SemiBold,
                )
                Text(
                    text = if (status.isReady) {
                        stringResource(R.string.settings_payments_stripe_backend_status_ready)
                    } else {
                        stringResource(R.string.settings_payments_stripe_backend_status_incomplete)
                    },
                    color = if (status.isReady) {
                        MaterialTheme.colorScheme.primary
                    } else {
                        MaterialTheme.colorScheme.onSurface.copy(alpha = 0.6f)
                    },
                )
            }
            SettingsBadge(
                text = if (status.isReady) {
                    stringResource(R.string.settings_payments_stripe_backend_badge_ready)
                } else {
                    stringResource(R.string.settings_payments_stripe_backend_badge_incomplete)
                },
                icon = Icons.Default.CheckCircle,
                isActive = status.isReady,
            )
        }

        Row(
            modifier = Modifier.padding(top = 12.dp),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
        ) {
            SettingsBadge(
                text = if (status.hasSecretKey) {
                    stringResource(R.string.settings_payments_stripe_secret_configured)
                } else {
                    stringResource(R.string.settings_payments_stripe_secret_missing)
                },
                icon = Icons.Default.CheckCircle,
                isActive = status.hasSecretKey,
            )
            SettingsBadge(
                text = if (status.hasWebhookSecret) {
                    stringResource(R.string.settings_payments_stripe_webhook_configured)
                } else {
                    stringResource(R.string.settings_payments_stripe_webhook_missing)
                },
                icon = Icons.Default.CheckCircle,
                isActive = status.hasWebhookSecret,
            )
        }

        Text(
            text = stringResource(R.string.settings_payments_stripe_secret_hint),
            modifier = Modifier.padding(top = 12.dp),
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
        )

        PremiumSettingsTextField(
            value = stripeSecretKey,
            onValueChange = onStripeSecretKeyChange,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 12.dp),
            label = { Text(stringResource(R.string.settings_payments_stripe_secret)) },
            placeholder = { Text(stringResource(R.string.settings_payments_stripe_secret_placeholder)) },
            singleLine = true,
            visualTransformation = PasswordVisualTransformation(),
        )

        PremiumSettingsTextField(
            value = stripeWebhookSecret,
            onValueChange = onStripeWebhookSecretChange,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 10.dp),
            label = { Text(stringResource(R.string.settings_payments_stripe_webhook)) },
            placeholder = { Text(stringResource(R.string.settings_payments_stripe_webhook_placeholder)) },
            singleLine = true,
            visualTransformation = PasswordVisualTransformation(),
        )

        BrandActionButton(
            text = stringResource(R.string.settings_payments_save_securely),
            onClick = onSave,
            accent = MaterialTheme.colorScheme.skydownAccent(),
            modifier = Modifier.padding(top = 12.dp),
        )
    }
}
