package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle

/** The caller's loaded records only. Counts cannot confirm a payment. */
@Composable
fun OrdersOverviewCard(orderCount: Int, completedOrders: Int) {
    val scheme = MaterialTheme.colorScheme
    Column(Modifier.testTag("orders.scene.opening"),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Shop)
        SkydownWorldSectionHeader(
            section = "22KYDWN / ORDERS",
            title = stringResource(R.string.order_overview_title),
            message = stringResource(R.string.order_overview_subtitle),
            world = SkydownAtmosphereWorld.Shop,
        ) {
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                BrandStatusChip(pluralStringResource(R.plurals.order_pill_order_count, orderCount, orderCount), scheme.primary)
                BrandStatusChip(stringResource(R.string.order_pill_done, completedOrders), scheme.primary)
                BrandStatusChip(stringResource(R.string.order_pill_open, (orderCount - completedOrders).coerceAtLeast(0)), scheme.primary)
            }
            Text(stringResource(R.string.order_overview_loaded_scope), style = SkydownBodyCaptionTextStyle, color = scheme.onSurfaceVariant)
        }
    }
}
