package com.nash.skyos.data

data class ManualFulfillmentRecord(
    val revision: Int = 0,
    val status: String = "preparing",
    val supplierReference: String = "",
    val trackingNumber: String = "",
    val trackingURL: String = "",
    val currency: String = "EUR",
    val productionMinor: Long? = null,
    val shippingMinor: Long? = null,
    val otherMinor: Long? = null,
)

data class ManualFulfillmentHistory(
    val revision: Int, val status: String, val actor: String, val timestamp: Long?,
    val reference: String, val tracking: String,
)

interface ManualFulfillmentRepository {
    suspend fun load(orderID: String): ManualFulfillmentRecord
    suspend fun save(orderID: String, record: ManualFulfillmentRecord): Int
    suspend fun history(orderID: String): List<ManualFulfillmentHistory>
    suspend fun notificationStatus(orderID: String): String
}
