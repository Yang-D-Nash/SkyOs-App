package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/** Presentation only: never submits production, payment or a notification. */
@Composable
fun FulfillmentContextCard(orderID: String) {
    val scheme = MaterialTheme.colorScheme
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Shop)
        SkydownWorkspaceHeader(section = "Shop · Bestellungen", title = stringResource(R.string.fulfillment_context_title),
            message = stringResource(R.string.fulfillment_context_subtitle), world = SkydownAtmosphereWorld.Shop)
        Text(stringResource(R.string.orders_scene_reference), style = com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle,
            color = scheme.onSurfaceVariant, modifier = Modifier.padding(horizontal = 16.dp))
        SelectionContainer { Text(orderID, style = com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle, fontFamily = FontFamily.Monospace,
            color = scheme.onSurfaceVariant, modifier = Modifier.padding(horizontal = 16.dp)) }
    }
}

@Composable
fun FulfillmentCustomerPreview(statusTitle: String, tracking: String) {
    val scheme = MaterialTheme.colorScheme
    Column(Modifier.fillMaxWidth().skydownPanelSurface(accent = scheme.primary, cornerRadius = SkydownUiTokens.elevatedPanelRadius,
        appearance = SkydownPanelAppearance.Quiet).padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp)) {
        Text(stringResource(R.string.fulfillment_preview_title), style = MaterialTheme.typography.labelLarge, color = scheme.primary)
        Text(statusTitle, style = MaterialTheme.typography.titleMedium)
        if (tracking.isNotBlank()) {
            Text(stringResource(R.string.fulfillment_preview_tracking), style = MaterialTheme.typography.labelMedium)
            SelectionContainer { Text(tracking, fontFamily = FontFamily.Monospace) }
        }
        Text(stringResource(R.string.fulfillment_preview_body), style = MaterialTheme.typography.bodySmall, color = scheme.onSurfaceVariant)
    }
}
