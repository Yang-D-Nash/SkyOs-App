package com.nash.skyos.data

import com.google.firebase.functions.FirebaseFunctions
import com.nash.skyos.model.MembershipPurchaseIntent
import com.nash.skyos.model.MembershipRecoveryAdmission

interface MembershipPurchaseAdmission {
    suspend fun inspect(accountID: String): MembershipRecoveryAdmission?
    suspend fun reserve(intent: MembershipPurchaseIntent)
    suspend fun cancel(intent: MembershipPurchaseIntent)
}
class FirebaseMembershipPurchaseAdmission : MembershipPurchaseAdmission {
    private val functions = FirebaseFunctions.getInstance("us-central1")
    override suspend fun inspect(accountID: String): MembershipRecoveryAdmission? {
        val result = functions.callWithAppCheckRetry("aiSubscriptionPurchaseGate", mapOf("action" to "inspect", "accountID" to accountID))
        val data = result.data as? Map<*, *> ?: error("Kaufstatus nicht lesbar.")
        check(data["accountID"] == accountID && data.containsKey("admission")) { "Kaufstatus nicht zugeordnet." }
        val raw = data["admission"] ?: return null
        val value = raw as? Map<*, *> ?: error("Kaufstatus nicht lesbar.")
        val status = value["status"] as? String; val provider = value["provider"] as? String; val productID = value["productID"] as? String
        check(status in listOf("reserved", "confirmed", "canceled") && provider in listOf("app_store", "play_store", "stripe") && !productID.isNullOrBlank()) { "Kaufstatus nicht eindeutig." }
        return MembershipRecoveryAdmission(status!!, provider!!, productID)
    }
    override suspend fun reserve(intent: MembershipPurchaseIntent) {
        val result = functions.callWithAppCheckRetry("aiSubscriptionPurchaseGate", intent.payload + ("action" to "reserve"))
        check((result.data as? Map<*, *>)?.let(intent::accepts) == true) { "Kaufstart nicht eindeutig bestätigt. Storestatus prüfen; nicht erneut kaufen." }
    }
    override suspend fun cancel(intent: MembershipPurchaseIntent) {
        val result = functions.callWithAppCheckRetry("aiSubscriptionPurchaseGate", mapOf("action" to "cancel", "accountID" to intent.accountID, "requestID" to intent.requestID))
        check((result.data as? Map<*, *>)?.get("canceled") == true) { "Abbruch nicht bestätigt. Storestatus vor Wiederholung prüfen." }
    }
}
