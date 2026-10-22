package com.nash.skyos.data

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Source
import com.google.firebase.functions.FirebaseFunctions
import kotlinx.coroutines.tasks.await

data class CheckoutPendingOutcome(val record: CheckoutPendingRecord, val message: String,
    val terminal: Boolean = false, val session: HostedCheckoutSession? = null, val paid: Boolean = false)

/** Server-only reconciliation; neither return URLs nor cache establish payment. */
class CheckoutPendingVerification {
    suspend fun closeUnaccepted(uid: String, pending: CheckoutPendingRecord): Boolean {
        val auth = FirebaseAuth.getInstance()
        check(auth.currentUser?.uid == uid) { "Bitte mit dem zugehörigen Konto anmelden." }
        val result = FirebaseFunctions.getInstance("us-central1").getHttpsCallable("recoverMerchCheckoutRequest")
            .call(mapOf("checkoutRequestID" to pending.requestId, "checkoutRequestProtocolVersion" to 2,
                "action" to "close_without_order")).await()
        check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
        val data = result.data as? Map<*, *> ?: error("Abschluss nicht bestätigt.")
        check(data["found"] == true && data["checkoutRequestID"] == pending.requestId.lowercase(java.util.Locale.ROOT) &&
            (data["checkoutRequestProtocolVersion"] as? Number)?.toInt() == 2) { "Abschluss nicht bestätigt." }
        if (data["state"] == "order_exists") return false
        check(data["state"] == "closed_without_order" && (data["closureVersion"] as? Number)?.toInt() == 1) {
            "Abschluss nicht bestätigt."
        }
        return true
    }
    suspend fun verify(uid: String, pending: CheckoutPendingRecord): CheckoutPendingOutcome {
        val auth = FirebaseAuth.getInstance()
        check(auth.currentUser?.uid == uid) { "Bitte mit dem zugehörigen Konto anmelden." }
        var record = pending
        var recovered: HostedCheckoutSession? = null
        run {
            val result = FirebaseFunctions.getInstance("us-central1").getHttpsCallable("recoverMerchCheckoutRequest")
                .call(mapOf("checkoutRequestID" to record.requestId, "checkoutRequestProtocolVersion" to 2, "action" to "recover")).await()
            check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
            val data = result.data as? Map<*, *> ?: error("Bestellstatus noch unklar.")
            if (data["found"] != true) return CheckoutPendingOutcome(record, "Vorgang noch nicht eindeutig. Keine zweite Bestellung starten; bitte Bestellungen oder Support prüfen.")
            if (data["state"] == "closed_without_order") {
                check(data["checkoutRequestID"] == record.requestId.lowercase(java.util.Locale.ROOT) &&
                    (data["checkoutRequestProtocolVersion"] as? Number)?.toInt() == 2 &&
                    (data["closureVersion"] as? Number)?.toInt() == 1) { "Abschlussquittung nicht bestätigt." }
                return CheckoutPendingOutcome(record, "Anfrage serverseitig ohne Bestellung geschlossen.", terminal = true)
            }
            check(data["state"] == null) { "Der Vorgang benötigt eine weitere Prüfung." }
            val orderId = data["orderId"] as? String ?: error("Bestellreferenz fehlt.")
            check(record.orderId == null || record.orderId == orderId) { "Bestellzuordnung hat sich geändert." }
            val url = data["checkoutUrl"] as? String ?: error("Checkout-Adresse fehlt.")
            val uri = java.net.URI(url)
            check(uri.scheme == "https" && uri.host == "checkout.stripe.com" && uri.userInfo == null) { "Checkout-Adresse nicht bestätigt." }
            recovered = HostedCheckoutSession(orderId, url, data["sessionId"] as? String)
            check(record.sessionId == null || record.sessionId == recovered.sessionId) { "Sitzungszuordnung hat sich geändert." }
            record = record.copy(orderId = orderId, sessionId = recovered.sessionId)
        }
        val id = requireNotNull(record.orderId)
        require(id.isNotBlank() && '/' !in id)
        val snapshot = FirebaseFirestore.getInstance().collection("orders").document(id).get(Source.SERVER).await()
        check(auth.currentUser?.uid == uid) { "Konto hat sich geändert." }
        check(snapshot.exists() && !snapshot.metadata.isFromCache && !snapshot.metadata.hasPendingWrites() &&
            snapshot.getString("orderOwnerUid") == uid) { "Bestellstatus noch nicht bestätigt." }
        check(record.sessionId == null || snapshot.getString("stripeCheckoutSessionId") == record.sessionId) { "Checkout-Zuordnung nicht bestätigt." }
        return when (snapshot.getString("paymentStatus")) {
            "confirmed" -> CheckoutPendingOutcome(record, "Zahlung serverseitig bestätigt. Details stehen in deinen Bestellungen.", true, paid = true)
            "expired", "failed" -> CheckoutPendingOutcome(record, "Checkout serverseitig abgelaufen oder fehlgeschlagen. Bitte Auswahl neu prüfen.", true)
            else -> CheckoutPendingOutcome(record, "Zahlung noch nicht bestätigt. Keine zweite Bestellung starten.", session = recovered)
        }
    }
}
