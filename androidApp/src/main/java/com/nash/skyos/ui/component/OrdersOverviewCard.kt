package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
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
            section = "SKYDOWN / ORDERS",
            title = stringResource(R.string.order_overview_title),
            message = stringResource(R.string.order_overview_subtitle),
            world = SkydownAtmosphereWorld.Shop,
            flush = true,
        ) {
            // Premium-Audit 04.12. (wie iOS): ruhige Zahlenzeile statt Chips; ohne Bestellungen keine „0 · 0 · 0“.
            if (orderCount > 0) {
                Text(listOf(pluralStringResource(R.plurals.order_pill_order_count, orderCount, orderCount),
                    stringResource(R.string.order_pill_done, completedOrders),
                    stringResource(R.string.order_pill_open, (orderCount - completedOrders).coerceAtLeast(0))).joinToString(" · "),
                    style = MaterialTheme.typography.labelLarge, color = scheme.onSurfaceVariant, maxLines = 1)
                Text(stringResource(R.string.order_overview_loaded_scope), style = SkydownBodyCaptionTextStyle, color = scheme.onSurfaceVariant)
            }
        }
    }
}
