package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.animation.animateContentSize
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ShoppingBag
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.model.MerchCartAddState
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownListTitleTextStyle
import com.nash.skyos.ui.theme.SkydownListMetaTextStyle
import com.nash.skyos.ui.theme.SkydownPrimaryActionTextStyle

/** Values and callbacks only. This footer neither resolves a variant nor authorizes a purchase. */
@Composable
internal fun MerchDetailPurchaseBar(
    selection: String, unitPrice: String, totalPrice: String, priceKnown: Boolean, quantity: Int,
    state: MerchCartAddState, canAdd: Boolean, actionTitle: String, holdMessage: String?,
    onAdd: () -> Unit, onContinueShopping: () -> Unit, onGoToCart: () -> Unit,
) {
    val scheme = MaterialTheme.colorScheme
    val largeText = LocalDensity.current.fontScale >= 1.5f
    // SKYDOWN Deep: keine harte Oberkante – die Leiste blendet nach oben weich aus (wie iOS).
    BoxWithConstraints(Modifier.fillMaxWidth().background(androidx.compose.ui.graphics.Brush.verticalGradient(
        0f to scheme.surface.copy(alpha = 0f), 0.18f to scheme.surface.copy(alpha = 0.94f), 1f to scheme.surface))) {
        val maximumHeight = if (constraints.hasBoundedHeight) maxHeight * 0.55f else 420.dp
        Column(Modifier.fillMaxWidth().heightIn(max = maximumHeight)
            .animateContentSize(skydownContentSizeRevealSpec(SkydownMotionTokens.statusEnterDurationMillis))
            .verticalScroll(rememberScrollState())
            .navigationBarsPadding().padding(horizontal = 20.dp).padding(bottom = 14.dp)
            .testTag("shop.detail.purchase_bar"), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
            androidx.compose.foundation.layout.Spacer(Modifier.height(SkydownUiTokens.stackSpacingPill))
            val selectionContent: @Composable () -> Unit = {
                Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                    Text(stringResource(R.string.shop_selection_title), style = SkydownBodyCaptionTextStyle,
                        color = scheme.onSurfaceVariant)
                    Text(selection, style = SkydownListTitleTextStyle, maxLines = if (largeText) Int.MAX_VALUE else 1,
                        overflow = androidx.compose.ui.text.style.TextOverflow.Ellipsis)
                    if (priceKnown) Text("$quantity × $unitPrice", style = SkydownListMetaTextStyle,
                        color = scheme.onSurfaceVariant)
                }
            }
            // Ohne Preis steht der Hinweis schon unter dem Titel – keine zweite Gesamt-Spalte (wie iOS).
            val priceContent: @Composable () -> Unit = {
                Column(verticalArrangement = Arrangement.spacedBy(2.dp), horizontalAlignment = Alignment.End) {
                    Text(stringResource(R.string.order_subtotal), style = SkydownBodyCaptionTextStyle,
                        color = scheme.onSurfaceVariant)
                    Text(totalPrice, style = SkydownPrimaryActionTextStyle, color = scheme.primary)
                }
            }
            if (largeText) Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                selectionContent(); if (priceKnown) priceContent()
            } else Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Column(Modifier.weight(1f)) { selectionContent() }
                if (priceKnown) priceContent()
            }
            if (priceKnown) Text(stringResource(R.string.shop_detail_price_shipping_checkout),
                style = SkydownBodyCaptionTextStyle, color = scheme.onSurfaceVariant)
            MerchCartAddFeedback(state, onContinueShopping, onGoToCart)
            if (state != MerchCartAddState.Added) {
                BrandActionButton(actionTitle, onAdd, accent = scheme.primary, icon = Icons.Default.ShoppingBag,
                    enabled = canAdd, isLoading = state == MerchCartAddState.Adding, modifier = Modifier.fillMaxWidth())
                Text(if (canAdd) stringResource(R.string.shop_cart_add_ready_detail)
                    else holdMessage ?: stringResource(R.string.shop_detail_prebuy_check),
                    style = MaterialTheme.typography.bodySmall, color = scheme.onSurfaceVariant,
                    modifier = Modifier.semantics { liveRegion = LiveRegionMode.Polite })
            }
        }
    }
}
