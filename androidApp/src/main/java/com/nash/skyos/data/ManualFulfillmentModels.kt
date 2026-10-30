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
    val shippingCarrier: String = "",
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

object ManualFulfillmentPresentation {
    val stages = listOf("preparing", "ordered", "shipped", "completed")
    val carriers = listOf("", "dhl", "hermes", "dpd", "gls", "ups", "fedex", "other")
    fun choices(saved: String): List<String> = stages.indexOf(saved).let { if (it < 0) emptyList() else stages.drop(it).take(2) }
    fun title(value: String): String = when (value) {
        "preparing" -> "Vorbereitung"; "ordered" -> "Produktion veranlasst"; "shipped" -> "Versandt"; "completed" -> "Abgeschlossen"; else -> "Status prüfen"
    }
    fun carrierTitle(value: String): String = when (value) {
        "" -> "Nicht angegeben"; "other" -> "Anderer Dienstleister"; "hermes" -> "Hermes"; "fedex" -> "FedEx"; else -> value.uppercase(java.util.Locale.ROOT)
    }
}
