package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.ReadOnlyComposable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.skydown.shared.model.Order
import java.text.DateFormat
import java.text.NumberFormat
import java.util.Currency
import java.util.Date
import java.util.Locale

/** Customer-readable snapshot and explicit tracking callback only. No order mutation or query. */
@Composable
internal fun OrdersOrderCard(order: Order, canManageOrders: Boolean, expanded: Boolean,
    onToggle: () -> Unit, onTrackShipment: (String) -> Unit, onManageFulfillment: (() -> Unit)? = null) {
    val buyer = order.customerName?.takeIf(String::isNotBlank) ?: order.userEmail
    val title = if (canManageOrders) buyer else order.items.firstOrNull()?.name?.takeIf(String::isNotBlank) ?: buyer
    val email = order.customerEmail?.takeIf(String::isNotBlank) ?: order.userEmail
    val payment = order.paymentStatus?.takeIf(String::isNotBlank)?.let { localOrderStatusLabel(it, technicalFallback = canManageOrders) }
    val shipping = order.fulfillmentStatus?.takeIf(String::isNotBlank)?.let { localOrderStatusLabel(it, technicalFallback = canManageOrders) }
    var showReferences by remember(order.id) { mutableStateOf(false) }
    val tracking = order.trackingURL?.takeIf { raw ->
        runCatching { java.net.URI(raw.trim()).let { it.scheme.equals("https", true) &&
            !it.host.isNullOrBlank() && it.userInfo == null } }.getOrDefault(false)
    }?.takeIf { !order.trackingNumber.isNullOrBlank() }
    val references = listOf(
        R.string.order_label_payment_provider to order.paymentProvider,
        R.string.order_label_payment_reference to order.paymentReference,
        R.string.order_label_fulfillment to order.fulfillmentProvider,
        R.string.order_label_shopify_order to order.shopifyOrderName,
        R.string.order_label_shopify_id to order.shopifyOrderId,
        R.string.order_label_shopify_sync to order.shopifySyncStatus?.let { localOrderStatusLabel(it) },
        R.string.order_label_stripe_checkout to order.stripeCheckoutStatus?.let { localOrderStatusLabel(it) },
        R.string.order_label_checkout_ref to order.stripeCheckoutSessionId,
        R.string.order_label_stripe_pi to order.stripePaymentIntentId,
        R.string.order_label_whatsapp to order.whatsApp,
        R.string.order_label_account_email to order.userEmail.takeIf { it != email },
        R.string.order_message to order.message,
    )
    SkydownCard(appearance = SkydownPanelAppearance.Quiet, contentPadding = PaddingValues(16.dp),
        modifier = Modifier.testTag("orders.card")) {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable)) {
            OrdersOrderSummary(title, DateFormat.getDateInstance(DateFormat.MEDIUM).format(Date(order.timestampEpochMillis)),
                order.totalAmount?.takeIf(Double::isFinite)?.let { orderMoney(it) }, order.items.sumOf { it.quantity }, order.isCompleted, payment, shipping)
            tracking?.let { url ->
                BrandActionButton(stringResource(R.string.orders_scene_track), { onTrackShipment(url) },
                    accent = MaterialTheme.colorScheme.primary, filled = false,
                    modifier = Modifier.fillMaxWidth().testTag("orders.card.tracking"))
            }
            onManageFulfillment?.let { manage ->
                BrandActionButton(stringResource(R.string.orders_scene_manage), manage,
                    accent = MaterialTheme.colorScheme.primary, filled = false,
                    modifier = Modifier.fillMaxWidth().testTag("orders.card.manage"))
            }
            VideoDisclosureSection(stringResource(R.string.orders_scene_details), expanded, onToggle) {
                Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable)) {
                    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                        order.id?.takeIf(String::isNotBlank)?.let { OrderMetadataLine(stringResource(R.string.orders_scene_reference), it) }
                        order.customerName?.takeIf(String::isNotBlank)?.let { OrderMetadataLine(stringResource(R.string.orders_scene_customer), it) }
                        order.shippingZone?.takeIf(String::isNotBlank)?.let { OrderMetadataLine(stringResource(R.string.orders_scene_shipping_zone), it) }
                        OrderMetadataLine(stringResource(R.string.order_label_contact), email)
                        order.paymentMethod?.takeIf(String::isNotBlank)?.let { OrderMetadataLine(stringResource(R.string.order_label_payment_method), it) }
                        payment?.let { OrderMetadataLine(stringResource(R.string.order_label_payment_status), it) }
                        shipping?.let { OrderMetadataLine(stringResource(R.string.order_label_fulfillment_status), it) }
                        order.shippingCarrier?.takeIf(String::isNotBlank)?.let {
                            OrderMetadataLine(stringResource(R.string.orders_scene_carrier),
                                com.nash.skyos.data.ManualFulfillmentPresentation.carrierTitle(it))
                        }
                        order.fulfillmentUpdatedAtEpochMillis?.let {
                            OrderMetadataLine(stringResource(R.string.orders_scene_updated),
                                DateFormat.getDateTimeInstance(DateFormat.SHORT, DateFormat.SHORT).format(Date(it)))
                        }
                        order.trackingNumber?.takeIf(String::isNotBlank)?.let { OrderMetadataLine(stringResource(R.string.order_label_tracking_number), it) }
                        order.shippingAddress?.takeIf(String::isNotBlank)?.let { OrderMetadataLine(stringResource(R.string.order_label_address), it) }
                    }
                    OrdersItemList(order.items)
                    if (order.subtotalAmount != null || order.shippingAmount != null || order.taxAmount != null || order.totalAmount != null) {
                        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                            Text(stringResource(R.string.order_sum_title), style = SkydownBodyCaptionTextStyle)
                            order.subtotalAmount?.let { OrderMetadataLine(stringResource(R.string.order_subtotal), orderMoney(it)) }
                            order.shippingAmount?.let { OrderMetadataLine(stringResource(R.string.order_shipping), orderMoney(it)) }
                            val tax = order.taxAmount; val rate = order.taxRate
                            if (tax != null && rate != null) OrderMetadataLine(stringResource(R.string.order_tax_included),
                                orderMoney(tax) + " · " + NumberFormat.getNumberInstance().format(rate) + "%")
                            order.totalAmount?.let { OrderMetadataLine(stringResource(R.string.order_total), orderMoney(it)) }
                        }
                    }
                    if (references.any { !it.second.isNullOrBlank() }) VideoDisclosureSection(
                        stringResource(R.string.orders_scene_references), showReferences, { showReferences = !showReferences }) {
                        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                            references.forEach { (label, value) ->
                                value?.takeIf(String::isNotBlank)?.let { OrderMetadataLine(stringResource(label), it) }
                            }
                        }
                    }
                }
            }
            if (canManageOrders) Text(stringResource(R.string.order_admin_protected_flow),
                style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}

private fun orderMoney(value: Double): String =
    NumberFormat.getCurrencyInstance().apply { currency = Currency.getInstance("EUR") }.format(value)

@Composable
@ReadOnlyComposable
private fun localOrderStatusLabel(raw: String, technicalFallback: Boolean = true): String {
    return when (raw.trim().lowercase()) {
        "manual_preparing" -> stringResource(R.string.order_state_manual_preparing)
        "manual_ordered" -> stringResource(R.string.order_state_manual_ordered)
        "manual_shipped" -> stringResource(R.string.order_state_fulfilled)
        "manual_completed" -> stringResource(R.string.order_state_succeeded)
        "pending", "checkout_pending" -> stringResource(R.string.order_state_pending)
        "open" -> stringResource(R.string.order_state_open)
        "confirmed" -> stringResource(R.string.order_state_confirmed)
        "paid" -> stringResource(R.string.order_state_paid)
        "processing" -> stringResource(R.string.order_state_processing)
        "fulfilled" -> stringResource(R.string.order_state_fulfilled)
        "unfulfilled" -> stringResource(R.string.order_state_unfulfilled)
        "success", "succeeded" -> stringResource(R.string.order_state_succeeded)
        "failed" -> stringResource(R.string.order_state_failed)
        "expired" -> stringResource(R.string.order_state_expired)
        "canceled", "cancelled" -> stringResource(R.string.order_state_canceled)
        "verification_failed" -> stringResource(R.string.orders_status_verification_failed)
        "inventory_review_required" -> stringResource(R.string.orders_status_inventory_review)
        "refunded" -> stringResource(R.string.orders_status_refunded)
        else -> if (!technicalFallback) stringResource(R.string.orders_status_unknown) else raw.replace("_", " ")
            .replaceFirstChar { if (it.isLowerCase()) it.titlecase(Locale.getDefault()) else it.toString() }
    }
}
