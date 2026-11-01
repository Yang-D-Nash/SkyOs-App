package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/** Counts describe the caller's loaded records, never a payment confirmation. */
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun OrdersOverviewCard(orderCount: Int, completedOrders: Int) {
    val scheme = MaterialTheme.colorScheme
    BrandHeroCard(eyebrow = "22KYDWN / ORDERS", title = stringResource(R.string.order_overview_title),
        subtitle = stringResource(R.string.order_overview_subtitle), accent = scheme.primary,
        secondaryAccent = scheme.secondary, marks = listOf(BrandArtwork.Sky22)) {
        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            BrandStatusChip(pluralStringResource(R.plurals.order_pill_order_count, orderCount, orderCount), scheme.primary)
            BrandStatusChip(stringResource(R.string.order_pill_done, completedOrders), scheme.primary)
            BrandStatusChip(stringResource(R.string.order_pill_open, (orderCount - completedOrders).coerceAtLeast(0)), scheme.primary)
        }
        Text(stringResource(R.string.order_overview_loaded_scope), style = MaterialTheme.typography.bodySmall, color = scheme.onSurfaceVariant)
    }
}
