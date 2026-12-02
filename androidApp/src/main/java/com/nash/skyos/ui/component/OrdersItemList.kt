package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownListTitleTextStyle
import com.skydown.shared.model.OrderItem
import java.text.NumberFormat
import java.util.Currency

/** Stored unit price only, never a reconstructed order total or supplier cost. */
@Composable
internal fun OrdersItemList(items: List<OrderItem>) {
    Column(Modifier.testTag("orders.card.items"), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable)) {
        items.forEach { item ->
            Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                Text(item.name, style = SkydownListTitleTextStyle)
                Text(listOfNotNull("${item.quantity} ×", item.size?.trim()?.takeIf(String::isNotEmpty),
                    item.color?.trim()?.takeIf(String::isNotEmpty)).joinToString(" · "),
                    style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
                item.unitPrice?.let { value ->
                    val price = remember(value) { NumberFormat.getCurrencyInstance().apply { currency = Currency.getInstance("EUR") }.format(value) }
                    OrderMetadataLine(stringResource(R.string.orders_scene_unit_price), price)
                }
                HorizontalDivider()
            }
        }
    }
}
