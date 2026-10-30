package com.nash.skyos.data

import com.google.firebase.Timestamp
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Query
import com.google.firebase.firestore.Source
import com.google.firebase.functions.FirebaseFunctions
import kotlinx.coroutines.tasks.await

class FirebaseManualFulfillmentRepository(
    private val firestore: FirebaseFirestore = FirebaseFirestore.getInstance(),
    private val functions: FirebaseFunctions = FirebaseFunctions.getInstance("us-central1"),
) : ManualFulfillmentRepository {
    override suspend fun load(orderID: String): ManualFulfillmentRecord {
        val data = firestore.collection("manualMerchFulfillment").document(orderID)
            .get(Source.SERVER).await().data.orEmpty()
        return ManualFulfillmentRecord(
            revision = (data["revision"] as? Number)?.toInt() ?: 0,
            status = data["status"] as? String ?: "preparing",
            supplierReference = data["supplierReference"] as? String ?: "",
            trackingNumber = data["trackingNumber"] as? String ?: "",
            trackingURL = data["trackingURL"] as? String ?: "",
            currency = data["currency"] as? String ?: "EUR",
            productionMinor = (data["productionMinor"] as? Number)?.toLong(),
            shippingMinor = (data["shippingMinor"] as? Number)?.toLong(),
            otherMinor = (data["otherMinor"] as? Number)?.toLong(),
            shippingCarrier = data["shippingCarrier"] as? String ?: "",
        )
    }

    override suspend fun save(orderID: String, record: ManualFulfillmentRecord): Int {
        val data = functions.getHttpsCallable("saveManualMerchFulfillment").call(mapOf(
            "orderId" to orderID, "expectedRevision" to record.revision, "status" to record.status,
            "supplierReference" to record.supplierReference, "trackingNumber" to record.trackingNumber,
            "trackingURL" to record.trackingURL, "currency" to record.currency,
            "shippingCarrier" to record.shippingCarrier,
            "productionMinor" to record.productionMinor, "shippingMinor" to record.shippingMinor,
            "otherMinor" to record.otherMinor,
        )).await().data as? Map<*, *> ?: error("Unklare Speicherantwort. Bitte neu laden.")
        val revision = (data["revision"] as? Number)?.toInt()
        check(data["saved"] == true && revision == record.revision + 1) {
            "Speichern nicht bestätigt. Bitte vor weiteren Änderungen neu laden."
        }
        return requireNotNull(revision)
    }

    override suspend fun history(orderID: String): List<ManualFulfillmentHistory> =
        firestore.collection("manualMerchFulfillment").document(orderID).collection("history")
            .orderBy("revision", Query.Direction.DESCENDING).limit(25).get(Source.SERVER).await()
            .documents.map { document ->
                val data = document.data.orEmpty()
                ManualFulfillmentHistory(
                    revision = (data["revision"] as? Number)?.toInt() ?: 0,
                    status = data["status"] as? String ?: "unknown",
                    actor = data["updatedBy"] as? String ?: "Unbekannt",
                    timestamp = (data["updatedAt"] as? Timestamp)?.toDate()?.time,
                    reference = data["supplierReference"] as? String ?: "",
                    tracking = data["trackingNumber"] as? String ?: "",
                )
            }

    override suspend fun notificationStatus(orderID: String): String {
        val data = firestore.collection("orderAdminNotifications").document(orderID)
            .get(Source.SERVER).await().data
            ?: return "Keine Benachrichtigung dokumentiert. Konfiguration prüfen; keine automatische Nachsendung."
        if (data["status"] == "processing") return "Versand gestartet, Abschluss unklar. Nicht blind erneut senden."
        return "E-Mail: ${delivery(data["adminEmailNotificationStatus"])} · Push: ${delivery(data["adminPushNotificationStatus"])}. Versandprotokoll, keine Lesebestätigung."
    }

    private fun delivery(value: Any?): String = when (value) {
        "sent" -> "an Anbieter übergeben"
        "partial" -> "teilweise fehlgeschlagen"
        "skipped_missing_smtp" -> "Mailversand nicht eingerichtet"
        "skipped_no_tokens" -> "kein Push-Gerät"
        "skipped_missing_owner" -> "Empfänger fehlt"
        "failed" -> "fehlgeschlagen"
        else -> "ungeklärt"
    }
}
