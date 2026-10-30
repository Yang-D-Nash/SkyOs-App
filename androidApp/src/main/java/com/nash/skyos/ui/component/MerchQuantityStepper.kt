package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Remove
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedIconButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/** Value-only buyer control; the checkout still validates quantity independently. */
@Composable
fun MerchQuantityStepper(quantity: Int, onChange: (Int) -> Unit) {
    FlowRow(modifier = Modifier.fillMaxWidth().testTag("shop.detail.quantity_stepper"),
        horizontalArrangement = Arrangement.spacedBy(16.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Text("${stringResource(R.string.shop_detail_quantity)}: $quantity",
            modifier = Modifier.align(Alignment.CenterVertically), style = MaterialTheme.typography.bodyMedium)
        Row(verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier.semantics { stateDescription = quantity.toString() }) {
            OutlinedIconButton(onClick = { onChange((quantity - 1).coerceIn(1, 10)) }, enabled = quantity > 1,
                modifier = Modifier.size(48.dp)) {
                Icon(Icons.Default.Remove, contentDescription = stringResource(R.string.cart_quantity_decrease))
            }
            OutlinedIconButton(onClick = { onChange((quantity + 1).coerceIn(1, 10)) }, enabled = quantity < 10,
                modifier = Modifier.size(48.dp)) {
                Icon(Icons.Default.Add, contentDescription = stringResource(R.string.cart_quantity_increase))
            }
        }
    }
}
