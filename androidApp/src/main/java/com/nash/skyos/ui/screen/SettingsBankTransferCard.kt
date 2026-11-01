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

@Composable
internal fun BankTransferAdminCard(
    configured: Boolean,
    enabledInCheckout: Boolean,
    accountHolder: String,
    iban: String,
    bic: String,
    bankName: String,
    paymentInstructions: String,
    onAccountHolderChange: (String) -> Unit,
    onIbanChange: (String) -> Unit,
    onBicChange: (String) -> Unit,
    onBankNameChange: (String) -> Unit,
    onPaymentInstructionsChange: (String) -> Unit,
    onSave: () -> Unit,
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
                    text = stringResource(R.string.settings_payments_bank_transfer_heading),
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.SemiBold,
                )
                Text(
                    text = if (configured) {
                        stringResource(R.string.settings_payments_bank_details_saved)
                    } else {
                        stringResource(R.string.settings_payments_bank_details_missing)
                    },
                    color = if (configured) {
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
            value = accountHolder,
            onValueChange = onAccountHolderChange,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 12.dp),
            label = { Text(stringResource(R.string.settings_payments_account_holder)) },
            singleLine = true,
        )
        PremiumSettingsTextField(
            value = iban,
            onValueChange = onIbanChange,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 10.dp),
            label = { Text(stringResource(R.string.settings_payments_iban)) },
            singleLine = true,
        )
        PremiumSettingsTextField(
            value = bic,
            onValueChange = onBicChange,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 10.dp),
            label = { Text(stringResource(R.string.settings_payments_bic)) },
            singleLine = true,
        )
        PremiumSettingsTextField(
            value = bankName,
            onValueChange = onBankNameChange,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 10.dp),
            label = { Text(stringResource(R.string.settings_payments_bank_name)) },
            singleLine = true,
        )
        PremiumSettingsTextField(
            value = paymentInstructions,
            onValueChange = onPaymentInstructionsChange,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 10.dp),
            label = { Text(stringResource(R.string.settings_payments_payment_note)) },
            minLines = 2,
            maxLines = 3,
        )

        SettingsToggleRow(
            title = stringResource(R.string.settings_payments_show_in_checkout),
            body = stringResource(R.string.settings_payments_show_in_checkout_bank_body),
            checked = enabledInCheckout,
            onCheckedChange = onToggleEnabled,
            modifier = Modifier.padding(top = 12.dp),
            enabled = configured,
        )

        BrandActionButton(
            text = if (configured) {
                stringResource(R.string.settings_payments_bank_action_update)
            } else {
                stringResource(R.string.settings_payments_bank_action_save)
            },
            onClick = onSave,
            accent = MaterialTheme.colorScheme.skydownAccent(),
            modifier = Modifier.padding(top = 12.dp),
        )
    }
}
