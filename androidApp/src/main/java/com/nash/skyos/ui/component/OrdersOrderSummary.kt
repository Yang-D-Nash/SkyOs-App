package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownPrimaryActionTextStyle
import com.nash.skyos.ui.theme.SkydownSectionHeadlineTextStyle

/** Supplied status labels stay separate; completion is not a payment confirmation. */
@Composable
internal fun OrdersOrderSummary(title: String, date: String, total: String?, quantity: Int,
    completed: Boolean, payment: String?, shipping: String?) {
    Column(Modifier.testTag("orders.card.summary"), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        Text(title, style = SkydownSectionHeadlineTextStyle, modifier = Modifier.semantics { heading() })
        Text(date + " · " + stringResource(R.string.orders_scene_quantity, quantity),
            style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
        if (completed) BrandStatusChip(stringResource(R.string.orders_scene_completed), MaterialTheme.colorScheme.primary)
        if (total != null) Text(total, style = SkydownPrimaryActionTextStyle, color = MaterialTheme.colorScheme.primary)
        else Text(stringResource(R.string.orders_scene_amount_unknown), style = SkydownBodyCaptionTextStyle,
            color = MaterialTheme.colorScheme.onSurfaceVariant)
        OrderMetadataLine(stringResource(R.string.orders_scene_payment), payment ?: stringResource(R.string.orders_scene_unknown))
        OrderMetadataLine(stringResource(R.string.orders_scene_shipping), shipping ?: stringResource(R.string.orders_scene_unknown))
    }
}
