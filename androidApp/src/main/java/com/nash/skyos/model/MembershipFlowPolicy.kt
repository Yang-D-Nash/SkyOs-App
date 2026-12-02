package com.nash.skyos.model

/** Presentation/admission only; no entitlement or payment authority. */
object MembershipFlowPolicy {
    fun mayPurchase(role: String?) = role == "user" || role == "subadmin"
    fun hasMapping(ids: List<String>) = ids.isNotEmpty() && ids.all { it.trim().isNotEmpty() } && ids.map(String::trim).distinct().size == ids.size
    fun canSell(enabled: Boolean, ids: List<String>) = enabled && hasMapping(ids)
    fun separatePlans(creator: List<String>, studio: List<String>) = creator.map(String::trim).filter(String::isNotEmpty).toSet()
        .intersect(studio.map(String::trim).filter(String::isNotEmpty).toSet()).isEmpty()
    fun isActive(status: String) = status.trim().lowercase() == "active"
    fun purchaseMessage(status: String, plan: String?) = when (status.trim().lowercase()) {
        "active" -> "${if (plan == "studio") "Studio" else if (plan == "creator") "Creator" else "Dein KI-Abo"} wurde serverseitig bestätigt."
        "pending" -> "Der Kauf wartet noch auf Bestätigung. Dein bisheriger Zugang bleibt unverändert."
        "inactive", "expired" -> "Kauf erkannt, aber ohne bestätigte aktive Laufzeit."
        "canceled", "cancelled" -> "Kauf erkannt. Der Server meldet keine aktive Freigabe."
        else -> "Kauf übermittelt. Eine aktive Freigabe ist noch nicht bestätigt; Kontostatus prüfen."
    }
    fun restoreMessage(statuses: List<String>) = when {
        statuses.isEmpty() -> "Keine passenden Storekäufe gefunden."
        statuses.any(::isActive) -> "Storekäufe wurden serverseitig abgeglichen."
        statuses.any { it.trim().lowercase() == "pending" } -> purchaseMessage("pending", null)
        else -> "Storestatus abgeglichen. Eine aktive Freigabe ist nicht bestätigt."
    }
    data class Offer(val token: String, val period: String, val displayPrice: String)
    data class Receipt(val productId: String, val purchaseToken: String, val orderId: String?, val pending: Boolean = false, val accountID: String? = null)
    fun accountID(uid: String): String = java.security.MessageDigest.getInstance("SHA-256").digest(uid.toByteArray(Charsets.UTF_8)).joinToString("") { "%02x".format(it) }
    fun matchingReceipt(productId: String?, receipts: List<Receipt>, accountID: String? = null): Receipt? = receipts.filter {
        !productId.isNullOrBlank() && it.productId == productId && it.purchaseToken.isNotBlank() && (accountID == null || it.accountID == accountID)
    }.distinct().singleOrNull()
    fun offer(offers: List<Offer>, annual: Boolean): Offer? = offers.filter {
        it.token.isNotBlank() && it.displayPrice.isNotBlank() && it.period == if (annual) "P1Y" else "P1M"
    }.distinct().singleOrNull()
}

class MembershipOperationGate {
    data class Ticket(val context: String, val id: String)
    var active: Ticket? = null; private set
    fun begin(context: String, id: String): Ticket? {
        if (context.isEmpty() || id.isEmpty() || active != null) return null
        return Ticket(context, id).also { active = it }
    }
    fun accepts(ticket: Ticket, context: String) = active == ticket && ticket.context == context
    fun end(ticket: Ticket): Boolean {
        if (active != ticket) { return false }
        active = null
        return true
    }
    fun invalidate() { active = null }
}
