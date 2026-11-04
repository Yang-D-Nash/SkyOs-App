package com.nash.skyos.data.repository

import com.google.firebase.Timestamp
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.auth.FirebaseUser
import com.google.firebase.firestore.DocumentSnapshot
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.FirebaseFirestoreException
import com.google.firebase.functions.FirebaseFunctions
import com.nash.skyos.R
import com.nash.skyos.data.AppTextResolver
import com.google.firebase.firestore.ListenerRegistration
import com.google.firebase.firestore.Query
import com.google.firebase.firestore.Source
import com.skydown.shared.model.UserRole
import com.skydown.shared.model.CartItem
import com.skydown.shared.model.Order
import com.skydown.shared.model.OrderItem
import com.skydown.shared.model.OrderSubmission
import com.skydown.shared.model.ShippingAddressData
import com.skydown.shared.repository.OrderRepository
import kotlinx.coroutines.tasks.await
import kotlinx.coroutines.ensureActive

class AndroidOrderRepository(
    private val auth: FirebaseAuth = FirebaseAuth.getInstance(),
    private val firestore: FirebaseFirestore = FirebaseFirestore.getInstance(),
    private val functions: FirebaseFunctions = FirebaseFunctions.getInstance("us-central1"),
) : OrderRepository {
    override fun acknowledgeDirectOrder(owner: String, orderId: String): Result<Unit> = runCatching {
        check(auth.currentUser?.uid == owner) { "Konto hat sich geändert." }
        com.nash.skyos.data.CheckoutPendingStore.completeDirectOrder(owner, orderId)
    }
    fun observeOrders(onChange: (Result<List<Order>>) -> Unit): ListenerRegistration? {
        val currentUser = auth.currentUser
            ?: run {
                onChange(
                    Result.failure(
                        IllegalStateException(AppTextResolver.string(R.string.order_error_signin_required_load)),
                    ),
                )
                return null
            }

        return ordersQueryFor(currentUser).addSnapshotListener { snapshot, error ->
            when {
                error != null -> onChange(Result.failure(mapOrdersReadError(error)))
                snapshot != null -> onChange(Result.success(snapshot.documents.mapNotNull(::mapOrder).sortedByDescending { it.timestampEpochMillis }))
            }
        }
    }

    override suspend fun loadOrders(): Result<List<Order>> {
        return runCatching {
            val currentUser = auth.currentUser ?: error(AppTextResolver.string(R.string.order_error_signin_required_load))
            ordersQueryFor(currentUser).get(Source.SERVER).await()
                .documents
                .mapNotNull(::mapOrder)
                .sortedByDescending { it.timestampEpochMillis }
        }
    }

    override suspend fun submitOrder(submission: OrderSubmission): Result<String> {
        return runCatching {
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
            val payload = mapOf(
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
                        "paymentMethod" to submission.paymentMethod,
                        "paymentStatus" to submission.paymentStatus,
                        "subtotalAmount" to submission.subtotalAmount,
                        "shippingAmount" to submission.shippingAmount,
                        "taxRate" to submission.taxRate,
                        "taxAmount" to submission.taxAmount,
                        "totalAmount" to submission.totalAmount,
                        "fulfillmentProvider" to submission.fulfillmentProvider,
                        "message" to submission.message,
                        "items" to orderItems,
                    )
            val owner = auth.currentUser?.uid ?: error("Bitte anmelden.")
            val intent = com.nash.skyos.data.CheckoutPendingStore.reserveDirectOrder(owner, org.json.JSONObject(payload).toString())
            check(auth.currentUser?.uid == owner) { "Konto hat sich geändert." }
            val response = functions.getHttpsCallable("submitMerchOrder")
                .call(payload + mapOf("directOrderRequestID" to intent.requestID)).await()
            kotlinx.coroutines.currentCoroutineContext().ensureActive()
            check(auth.currentUser?.uid == owner) { "Konto hat sich geändert." }
            check(com.nash.skyos.data.CheckoutPendingStore.loadDirectOrder(owner) == intent) {
                "Gesicherte Bestellanfrage hat sich geändert. Bitte Bestellungen prüfen."
            }

            val data = response.data
            val receipt = when (data) {
                is Map<*, *> -> (data["orderId"] as? String)?.takeIf { it.isNotBlank() }
                is String -> data.takeIf { it.isNotBlank() }
                else -> null
            } ?: error(AppTextResolver.string(R.string.order_error_server_create_failed))
            check(receipt == com.nash.skyos.data.CheckoutPendingStore.expectedDirectOrderID(owner, intent.requestID)) {
                "Bestellquittung passt nicht zur gesicherten Anfrage. Bitte Bestellungen prüfen."
            }
            com.nash.skyos.data.CheckoutPendingStore.validateDirectOrderReceipt(intent, receipt)
            receipt
        }
    }

    override suspend fun toggleCompleted(orderId: String, isCompleted: Boolean): Result<Unit> {
        return Result.failure(IllegalStateException("Bitte den dokumentierten Abwicklungsprozess verwenden."))
    }

    override suspend fun deleteOrder(orderId: String): Result<Unit> {
        return Result.failure(IllegalStateException("Bestellungen werden nicht gelöscht. Storno oder Erstattung müssen nachvollziehbar bearbeitet werden."))
    }

    private fun ordersQueryFor(currentUser: FirebaseUser): Query {
        val currentEmail = currentUser.email?.trim()?.lowercase().orEmpty()
        return if (currentEmail == UserRole.OWNER_EMAIL) {
            firestore.collection("orders").orderBy("timestamp")
        } else {
            firestore.collection("orders").whereEqualTo("orderOwnerUid", currentUser.uid)
        }
    }

    private fun mapOrder(document: DocumentSnapshot): Order? {
        val data = document.data ?: return null
        val rawItems = (data["items"] as? List<*>)
            ?.mapNotNull { it as? Map<*, *> }
            .orEmpty()

        return Order(
            id = document.id,
            userEmail = data["userEmail"] as? String ?: "",
            customerName = data["customerName"] as? String,
            customerEmail = data["customerEmail"] as? String,
            whatsApp = data["whatsApp"] as? String,
            shippingAddress = data["shippingAddress"] as? String,
            shippingAddressData = data["shippingAddressData"].toShippingAddressData(),
            shippingZone = data["shippingZone"] as? String,
            shippingCountryCode = data["shippingCountryCode"] as? String,
            paymentMethod = (data["paymentMethod"] as? String)?.takeIf { it.isNotBlank() },
            paymentProvider = (data["paymentProvider"] as? String)?.takeIf { it.isNotBlank() },
            paymentStatus = data["paymentStatus"] as? String,
            paymentReference = (data["paymentReference"] as? String)?.takeIf { it.isNotBlank() },
            subtotalAmount = (data["subtotalAmount"] as? Number)?.toDouble(),
            shippingAmount = (data["shippingAmount"] as? Number)?.toDouble(),
            shippingPriceCharged = (data["shippingPriceCharged"] as? Number)?.toDouble(),
            taxRate = (data["taxRate"] as? Number)?.toDouble(),
            taxAmount = (data["taxAmount"] as? Number)?.toDouble(),
            totalAmount = (data["totalAmount"] as? Number)?.toDouble(),
            fulfillmentProvider = data["fulfillmentProvider"] as? String,
            fulfillmentStatus = data["fulfillmentStatus"] as? String,
            trackingNumber = data["trackingNumber"] as? String,
            trackingURL = data["trackingURL"] as? String,
            shippingCarrier = data["shippingCarrier"] as? String,
            fulfillmentUpdatedAtEpochMillis = (data["fulfillmentUpdatedAt"] as? Timestamp)?.toDate()?.time,
            shopifyOrderId = data["shopifyOrderId"] as? String,
            shopifyOrderName = data["shopifyOrderName"] as? String,
            shopifySyncStatus = data["shopifySyncStatus"] as? String,
            stripeCheckoutSessionId = (data["stripeCheckoutSessionId"] as? String)?.takeIf { it.isNotBlank() },
            stripePaymentIntentId = (data["stripePaymentIntentId"] as? String)?.takeIf { it.isNotBlank() },
            stripeCheckoutStatus = (data["stripeCheckoutStatus"] as? String)?.takeIf { it.isNotBlank() },
            message = data["message"] as? String,
            items = rawItems.mapIndexed { index, item ->
                OrderItem(
                    id = item["id"] as? String ?: "${document.id}-$index",
                    name = item["name"] as? String ?: "",
                    quantity = (item["quantity"] as? Number)?.toInt() ?: 0,
                    size = item["size"] as? String,
                    color = item["color"] as? String,
                    productId = item["productId"] as? String,
                    shopifyVariantId = item["shopifyVariantId"] as? String,
                    sku = item["sku"] as? String,
                    unitPrice = (item["unitPrice"] as? Number)?.toDouble(),
                )
            },
            isCompleted = data["isCompleted"] as? Boolean ?: false,
            timestampEpochMillis = (data["timestamp"] as? Timestamp)?.toDate()?.time ?: 0L,
        )
    }

    private fun mapOrdersReadError(error: Exception): Exception {
        val firestoreError = error as? FirebaseFirestoreException
        return if (firestoreError?.code == FirebaseFirestoreException.Code.PERMISSION_DENIED) {
            IllegalStateException(AppTextResolver.string(R.string.order_error_permission_denied_load))
        } else {
            error
        }
    }
}

private fun Any?.toShippingAddressData(): ShippingAddressData? {
    val data = this as? Map<*, *> ?: return null
    val address1 = data["address1"] as? String ?: return null
    val city = data["city"] as? String ?: return null
    val zip = data["zip"] as? String ?: return null
    val countryCode = data["countryCode"] as? String ?: return null
    val countryName = data["countryName"] as? String ?: return null

    return ShippingAddressData(
        address1 = address1,
        address2 = data["address2"] as? String ?: "",
        city = city,
        zip = zip,
        countryCode = countryCode,
        countryName = countryName,
    )
}
