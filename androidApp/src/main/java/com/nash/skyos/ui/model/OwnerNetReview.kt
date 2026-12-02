package com.nash.skyos.ui.model

import kotlinx.serialization.Serializable

data class OwnerNetReviewContext(val uid: String, val epoch: Long)
@Serializable data class OwnerNetReportRow(val reportKey: String, val reportMonth: String, val status: String)
@Serializable data class OwnerNetReportList(val schemaVersion: Int, val status: String, val limitedTo: Int? = null, val reports: List<OwnerNetReportRow>? = null)
@Serializable data class OwnerNetProduct(val productId: String, val netEurMicros: Long, val limitEurMicros: Long, val allocatedEurMicros: Long)
@Serializable data class OwnerNetReview(
    val schemaVersion: Int, val currency: String, val reportKey: String, val reportMonth: String,
    val reviewedAtMillis: Long, val status: String, val reason: String,
    val reportHash: String? = null, val policyHash: String? = null, val aiPolicyHash: String? = null, val policyRevision: String? = null,
    val reportNetEurMicros: Long? = null, val reserveEurMicros: Long? = null, val limitEurMicros: Long? = null,
    val allocatedEurMicros: Long? = null, val remainingEurMicros: Long? = null, val validUntilMillis: Long? = null,
    val products: List<OwnerNetProduct>,
) {
    val valid: Boolean get() {
        if (schemaVersion != 1 || currency != "EUR" || !hashValid(reportKey) || reviewedAtMillis <= 0 ||
            status !in listOf("ready", "approved", "blocked") || products.size > 16) return false
        if (status == "blocked") return products.isEmpty()
        if (listOf(reportHash, policyHash, aiPolicyHash).any { it == null || !hashValid(it) } || policyRevision.isNullOrEmpty()) return false
        val net = reportNetEurMicros ?: return false; val reserve = reserveEurMicros ?: return false
        val limit = limitEurMicros ?: return false; val allocated = allocatedEurMicros ?: return false; val remaining = remainingEurMicros ?: return false
        return listOf(net, reserve, limit, allocated, remaining).all { it in 0..MAX_SAFE } && allocated <= limit &&
            remaining == limit - allocated && reserve <= net && limit <= net - reserve && (validUntilMillis ?: 0) > 0 &&
            products.isNotEmpty() && products.map { it.productId }.distinct().size == products.size && products.all {
                it.productId.isNotEmpty() && it.productId.length <= 200 && it.netEurMicros in -MAX_SAFE..MAX_SAFE &&
                    it.limitEurMicros >= 0 && it.limitEurMicros <= maxOf(0, it.netEurMicros) && it.allocatedEurMicros in 0..it.limitEurMicros
            }
    }
    fun fresh(now: Long) = reviewedAtMillis <= now && now - reviewedAtMillis < 300_000 && (status != "ready" || (validUntilMillis ?: 0) > now)
    companion object {
        const val MAX_SAFE = 9_007_199_254_740_991L
        fun hashValid(value: String) = value.length == 64 && value.all { it in '0'..'9' || it in 'a'..'f' }
    }
}
@Serializable data class OwnerNetApproval(
    val reportKey: String, val reportHash: String, val policyHash: String, val aiPolicyHash: String, val policyRevision: String,
    val reviewedAtMillis: Long, val requestId: String, val acknowledgePooledFinancing: Boolean = true,
    val acknowledgeNotBankPayout: Boolean = true, val action: String = "approve",
)
@Serializable data class OwnerNetApprovalResult(val schemaVersion: Int, val status: String, val reportKey: String, val requestId: String, val credited: Boolean)
interface OwnerNetReviewServing {
    suspend fun reports(): OwnerNetReportList
    suspend fun inspect(reportKey: String): OwnerNetReview
    suspend fun approve(approval: OwnerNetApproval): OwnerNetApprovalResult
}
enum class OwnerNetReviewPhase { Idle, Loading, Unavailable, List, Review, Submitting, Confirmed, NeedsCheck, Expired, Failed }
data class OwnerNetReviewState(
    val phase: OwnerNetReviewPhase = OwnerNetReviewPhase.Idle, val reports: List<OwnerNetReportRow> = emptyList(), val review: OwnerNetReview? = null,
    val pooled: Boolean = false, val notPayout: Boolean = false,
) { val busy get() = phase == OwnerNetReviewPhase.Loading || phase == OwnerNetReviewPhase.Submitting }
