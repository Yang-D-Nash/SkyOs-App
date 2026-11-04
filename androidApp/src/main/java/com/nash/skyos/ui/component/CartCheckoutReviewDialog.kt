package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.skydown.shared.model.CartItem

/** The values being reviewed stay fixed; the owner revalidates their source before any side effect. */
@Composable
fun CartCheckoutReviewDialog(items: List<CartItem>, customer: String, address: String, payment: String,
    total: String, hosted: Boolean, onConfirm: () -> Unit, onDismiss: () -> Unit) {
    AlertDialog(onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.cart_action_review_order)) },
        text = {
            Column(Modifier.fillMaxWidth().heightIn(max = 420.dp).verticalScroll(rememberScrollState())
                .testTag("cart.checkout.review"), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                Text(stringResource(R.string.cart_selection_review), style = MaterialTheme.typography.bodyMedium)
                items.forEach { line ->
                    Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                        Text(line.item.name, style = MaterialTheme.typography.titleSmall)
                        Text(listOfNotNull("${line.quantity} × ${line.size}", line.color?.takeIf(String::isNotBlank))
                            .joinToString(" · "), style = MaterialTheme.typography.bodySmall)
                    }
                }
                Text("${stringResource(R.string.order_total)}: $total", style = MaterialTheme.typography.titleMedium)
                Text(stringResource(R.string.cart_contact_title), style = MaterialTheme.typography.labelLarge)
                Text(customer, style = MaterialTheme.typography.bodyMedium)
                Text(stringResource(R.string.cart_shipping_title), style = MaterialTheme.typography.labelLarge)
                Text(address, style = MaterialTheme.typography.bodyMedium)
                Text("${stringResource(R.string.cart_pulse_payment)}: $payment", style = MaterialTheme.typography.bodyMedium)
            }
        },
        confirmButton = { TextButton(onClick = onConfirm) {
            Text(stringResource(if (hosted) R.string.cart_action_continue_securely else R.string.cart_action_confirm_order))
        } },
        dismissButton = { TextButton(onClick = onDismiss) { Text(stringResource(R.string.common_cancel)) } })
}
