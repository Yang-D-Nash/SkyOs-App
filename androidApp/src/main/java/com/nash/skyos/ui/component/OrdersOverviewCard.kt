package com.nash.skyos.ui.component

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownCinemaEditorialTextStyle
import com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle

private object OrdersOpeningTokens { val markSize = 52.dp }

/** The caller's loaded records only. Counts cannot confirm a payment. */
@Composable
fun OrdersOverviewCard(orderCount: Int, completedOrders: Int) {
    val scheme = MaterialTheme.colorScheme
    Column(Modifier.testTag("orders.scene.opening"),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
            verticalAlignment = Alignment.CenterVertically) {
            Image(painterResource(R.drawable.skydown_x22_brand_logo), contentDescription = null,
                contentScale = ContentScale.Fit, modifier = Modifier.size(OrdersOpeningTokens.markSize))
            Text("22KYDWN / ORDERS", style = SkydownSectionEyebrowTextStyle, color = scheme.onSurfaceVariant)
        }
        SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Shop)
        Text(stringResource(R.string.order_overview_title), style = SkydownCinemaEditorialTextStyle,
            modifier = Modifier.semantics { heading() })
        Text(stringResource(R.string.order_overview_subtitle), style = MaterialTheme.typography.bodyLarge, color = scheme.onSurfaceVariant)
        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            BrandStatusChip(pluralStringResource(R.plurals.order_pill_order_count, orderCount, orderCount), scheme.primary)
            BrandStatusChip(stringResource(R.string.order_pill_done, completedOrders), scheme.primary)
            BrandStatusChip(stringResource(R.string.order_pill_open, (orderCount - completedOrders).coerceAtLeast(0)), scheme.primary)
        }
        Text(stringResource(R.string.order_overview_loaded_scope), style = SkydownBodyCaptionTextStyle, color = scheme.onSurfaceVariant)
    }
}
