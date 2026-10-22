package com.nash.skyos.data

import com.google.firebase.functions.FirebaseFunctions
import com.nash.skyos.R
import com.skydown.shared.model.OrderSubmission
import kotlinx.coroutines.tasks.await

data class HostedCheckoutSession(
    val orderId: String,
    val checkoutUrl: String,
    val sessionId: String? = null,
)

class HostedMerchCheckoutClient(
    private val functions: FirebaseFunctions = FirebaseFunctions.getInstance("us-central1"),
) {
    suspend fun startCheckout(
        submission: OrderSubmission,
        paymentMethod: String,
        platform: String = "android",
        requestId: String,
        ownerUid: String,
    ): Result<HostedCheckoutSession> {
        return runCatching {
            check(com.google.firebase.auth.FirebaseAuth.getInstance().currentUser?.uid == ownerUid) { "Konto hat sich geändert." }
            java.util.UUID.fromString(requestId)
            val orderItems = submission.items.map { item ->
                mapOf(
                    "productId" to item.item.id,
                    "name" to item.item.name,
                    "quantity" to item.quantity,
                    "size" to item.size,
                    "color" to item.color,
                    "shopifyVariantId" to item.shopifyVariantId,
                    "catalogVariantId" to item.catalogVariantId,
                    "sku" to item.sku,
                    "unitPrice" to (item.unitPrice ?: item.item.price),
                )
            }

            val response = functions
                .getHttpsCallable("startMerchCheckoutV2")
                .call(
                    mapOf(
                        "userEmail" to submission.userEmail,
                        "customerName" to submission.customerName,
                        "customerEmail" to submission.customerEmail,
                        "whatsApp" to submission.whatsApp,
                        "shippingAddress" to submission.shippingAddress,
                        "shippingAddressData" to mapOf(
                            "address1" to submission.shippingAddressData.address1,
                            "address2" to submission.shippingAddressData.address2,
                            "city" to submission.shippingAddressData.city,
                            "zip" to submission.shippingAddressData.zip,
                            "countryCode" to submission.shippingAddressData.countryCode,
                            "countryName" to submission.shippingAddressData.countryName,
                        ),
                        "shippingZone" to submission.shippingZone,
                        "shippingCountryCode" to submission.shippingCountryCode,
                        "paymentMethod" to paymentMethod,
                        "subtotalAmount" to submission.subtotalAmount,
                        "shippingAmount" to submission.shippingAmount,
                        "taxRate" to submission.taxRate,
                        "taxAmount" to submission.taxAmount,
                        "totalAmount" to submission.totalAmount,
                        "fulfillmentProvider" to submission.fulfillmentProvider,
                        "message" to submission.message,
                        "items" to orderItems,
                        "platform" to platform,
                        "checkoutRequestID" to requestId,
                        "checkoutRequestProtocolVersion" to 2,
                    ),
                )
                .await()

            val data = response.data as? Map<*, *>
                ?: error(AppTextResolver.string(R.string.checkout_error_hosted_prepare_failed))
            check(com.google.firebase.auth.FirebaseAuth.getInstance().currentUser?.uid == ownerUid) { "Konto hat sich geändert." }

            val orderId = (data["orderId"] as? String)?.takeIf { it.isNotBlank() }
                ?: error(AppTextResolver.string(R.string.checkout_error_hosted_missing_order_id))
            val checkoutUrl = (data["checkoutUrl"] as? String)?.takeIf { it.isNotBlank() }
                ?: error(AppTextResolver.string(R.string.checkout_error_hosted_missing_url))
            val destination = java.net.URI(checkoutUrl)
            require(destination.scheme == "https" && destination.host == "checkout.stripe.com" && destination.userInfo == null) {
                "Checkout-Adresse nicht bestätigt. Bitte Bestellstatus prüfen."
            }
            require('/' !in orderId && orderId.length <= 200)

            HostedCheckoutSession(
                orderId = orderId,
                checkoutUrl = checkoutUrl,
                sessionId = (data["sessionId"] as? String)?.takeIf { it.isNotBlank() },
            )
        }
    }
}
