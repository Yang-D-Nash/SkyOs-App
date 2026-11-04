package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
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
import com.nash.skyos.R

/** Supplied server-state presentation only. A browser return never confirms payment or cancels an order. */
@Composable
fun CartCheckoutRecoveryCard(contextKey: String, pending: Boolean, busy: Boolean, canRestore: Boolean,
    canCloseUnknown: Boolean, resumeUrl: String?, message: String?, onCheck: () -> Unit,
    onRestore: () -> Unit, onDiscard: () -> Unit, onCloseUnknown: () -> Unit, onOpenCheckout: (String) -> Unit,
    onOpenOrders: () -> Unit = {}) {
    var confirmation by remember(contextKey) { mutableStateOf<String?>(null) }
    confirmation?.let { action ->
        val closing = action == "close"
        AlertDialog(onDismissRequest = { if (!busy) confirmation = null },
            title = { Text(stringResource(if (closing) R.string.cart_resume_close_title else R.string.cart_resume_discard_title)) },
            text = { Text(stringResource(if (closing) R.string.cart_resume_close_body else R.string.cart_resume_discard_body)) },
            confirmButton = { TextButton(onClick = {
                confirmation = null
                if (!busy && closing && canCloseUnknown) onCloseUnknown()
                else if (!busy && !closing && canRestore) onDiscard()
            }, enabled = !busy && (if (closing) canCloseUnknown else canRestore)) {
                Text(stringResource(if (closing) R.string.cart_resume_close_confirm else R.string.cart_resume_discard_confirm))
            } },
            dismissButton = { TextButton(onClick = { confirmation = null }, enabled = !busy) {
                Text(stringResource(R.string.common_cancel))
            } })
    }
    SkydownCard(appearance = SkydownPanelAppearance.Quiet) {
        Column(Modifier.fillMaxWidth().testTag("cart.checkout.recovery"),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
            Text(stringResource(R.string.cart_resume_title), style = MaterialTheme.typography.titleMedium)
            Text(message ?: stringResource(R.string.cart_resume_message), style = MaterialTheme.typography.bodyMedium)
            Text(stringResource(R.string.cart_resume_return_hint), style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant)
            if (pending) BrandActionButton(
                text = stringResource(if (busy) R.string.cart_resume_checking else R.string.cart_resume_check),
                onClick = onCheck, enabled = !busy, isLoading = busy,
                accent = MaterialTheme.colorScheme.primary, modifier = Modifier.fillMaxWidth())
            if (canRestore) {
                BrandActionButton(text = stringResource(R.string.cart_recovery_restore), onClick = onRestore,
                    enabled = !busy, accent = MaterialTheme.colorScheme.primary, modifier = Modifier.fillMaxWidth())
                TextButton(onClick = { confirmation = "discard" }, enabled = !busy, modifier = Modifier.fillMaxWidth()) {
                    Text(stringResource(R.string.cart_resume_discard))
                }
            }
            if (resumeUrl != null) BrandActionButton(text = stringResource(R.string.cart_resume_open),
                onClick = { onOpenCheckout(resumeUrl) }, enabled = !busy, filled = false,
                accent = MaterialTheme.colorScheme.primary, modifier = Modifier.fillMaxWidth())
            if (canCloseUnknown) TextButton(onClick = { confirmation = "close" }, enabled = !busy,
                modifier = Modifier.fillMaxWidth()) { Text(stringResource(R.string.cart_resume_close)) }
            TextButton(onClick = onOpenOrders, modifier = Modifier.fillMaxWidth()) {
                Text(stringResource(R.string.cart_resume_orders))
            }
        }
    }
}
