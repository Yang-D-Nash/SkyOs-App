package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/** Native presentation only: no transport until the original intent is explicitly confirmed. */
@Composable
fun DirectOrderRecoveryCard(context: String, requestID: String?, summary: String, message: String?, busy: Boolean,
    canResume: Boolean, onRefresh: () -> Unit, onResume: (String) -> Unit, onOrders: () -> Unit) {
    var confirmation by remember(context, requestID) { mutableStateOf<String?>(null) }
    confirmation?.let { expected ->
        AlertDialog(onDismissRequest = { if (!busy) confirmation = null }, title = { Text(stringResource(R.string.cart_direct_recovery_confirm_title)) },
            text = { Text(stringResource(R.string.cart_direct_recovery_confirm_body)) },
            confirmButton = { TextButton(enabled = canResume && !busy, onClick = {
                confirmation = null
                if (requestID == expected) onResume(expected)
            }) { Text(stringResource(R.string.cart_direct_recovery_confirm_action)) } },
            dismissButton = { TextButton(onClick = { confirmation = null }, enabled = !busy) { Text(stringResource(R.string.common_cancel)) } })
    }
    SkydownCard(appearance = SkydownPanelAppearance.Quiet, contentPadding = PaddingValues(14.dp)) {
        Column(Modifier.testTag("cart.direct.recovery"), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
            CartRecoveryHeader(stringResource(R.string.cart_direct_recovery_title), summary,
                message ?: stringResource(R.string.cart_direct_recovery_hint), busy)
            BrandActionButton(stringResource(if (busy) R.string.cart_recovery_busy else R.string.cart_direct_recovery_resume), { confirmation = requestID },
                accent = MaterialTheme.colorScheme.primary, enabled = canResume && !busy, isLoading = busy, modifier = Modifier.fillMaxWidth())
            BrandActionButton(stringResource(R.string.cart_resume_orders), onOrders,
                accent = MaterialTheme.colorScheme.primary, filled = false, modifier = Modifier.fillMaxWidth())
            TextButton(onClick = onRefresh, enabled = !busy, modifier = Modifier.fillMaxWidth().heightIn(min = SkydownActionTokens.minimumTarget)) {
                Text(stringResource(R.string.cart_direct_recovery_reload))
            }
        }
    }
}
