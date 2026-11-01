package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.ErrorOutline
import androidx.compose.material.icons.filled.ShoppingCart
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.model.MerchCartAddState

/** Only post-add feedback. Never a second pre-add confirmation or claim that payment succeeded. */
@Composable
fun MerchCartAddFeedback(
    state: MerchCartAddState,
    onContinueShopping: () -> Unit,
    onGoToCart: () -> Unit,
) {
    when (state) {
        MerchCartAddState.Idle, MerchCartAddState.Adding -> Unit
        MerchCartAddState.Added -> Column(
            modifier = Modifier.fillMaxWidth().testTag("shop.cart.add.success")
                .semantics { liveRegion = LiveRegionMode.Polite },
            verticalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Icon(Icons.Default.CheckCircle, contentDescription = null,
                    modifier = Modifier.size(20.dp), tint = MaterialTheme.colorScheme.primary)
                Text(stringResource(R.string.shop_cart_add_success_title),
                    style = MaterialTheme.typography.titleSmall, color = MaterialTheme.colorScheme.primary)
            }
            Text(stringResource(R.string.shop_cart_add_success_detail), style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant)
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                BrandActionButton(stringResource(R.string.shop_cart_add_action_open_cart), onGoToCart,
                    accent = MaterialTheme.colorScheme.primary, modifier = Modifier.fillMaxWidth(), icon = Icons.Default.ShoppingCart)
                BrandActionButton(stringResource(R.string.shop_cart_add_action_continue), onContinueShopping,
                    accent = MaterialTheme.colorScheme.primary, modifier = Modifier.fillMaxWidth(), filled = false)
            }
        }
        is MerchCartAddState.Failed -> Column(
            modifier = Modifier.fillMaxWidth().testTag("shop.cart.add.failure")
                .semantics { liveRegion = LiveRegionMode.Polite },
            verticalArrangement = Arrangement.spacedBy(4.dp),
        ) {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Icon(Icons.Default.ErrorOutline, contentDescription = null,
                    modifier = Modifier.size(20.dp), tint = MaterialTheme.colorScheme.error)
                Text(stringResource(R.string.shop_cart_add_failure_title),
                    style = MaterialTheme.typography.titleSmall, color = MaterialTheme.colorScheme.error)
            }
            Text(state.message.ifBlank { stringResource(R.string.shop_error_variant_add_failed) },
                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.error)
            BrandActionButton(stringResource(R.string.shop_cart_add_action_open_cart), onGoToCart,
                accent = MaterialTheme.colorScheme.primary, modifier = Modifier.fillMaxWidth(),
                icon = Icons.Default.ShoppingCart, filled = false)
        }
    }
}
