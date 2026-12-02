package com.nash.skyos.model

// Admission only; never grants subscription access.
data class MembershipPurchaseIntent(val accountID: String, val requestID: String, val provider: String, val plan: String, val period: String, val productID: String) {
    val payload get() = mapOf("accountID" to accountID, "requestID" to requestID, "provider" to provider, "plan" to plan, "period" to period, "productID" to productID)
    fun accepts(response: Map<*, *>) = response["launchAllowed"] == true && payload.all { (key, value) -> response[key] == value }
}
