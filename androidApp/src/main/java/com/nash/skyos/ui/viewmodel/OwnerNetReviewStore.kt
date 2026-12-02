package com.nash.skyos.ui.viewmodel

import com.nash.skyos.ui.model.OwnerNetApproval
import com.nash.skyos.ui.model.OwnerNetReview
import com.nash.skyos.ui.model.OwnerNetReviewContext
import com.nash.skyos.ui.model.OwnerNetReviewPhase
import com.nash.skyos.ui.model.OwnerNetReviewServing
import com.nash.skyos.ui.model.OwnerNetReviewState
import java.util.UUID
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow

/** Ephemeral owner review with injected transport. Financial authority remains server-owned. */
class OwnerNetReviewStore(
    private val service: OwnerNetReviewServing, private val current: () -> OwnerNetReviewContext?,
    private val now: () -> Long = System::currentTimeMillis,
) {
    private val mutable = MutableStateFlow(OwnerNetReviewState())
    val state = mutable.asStateFlow()
    private var origin: OwnerNetReviewContext? = null
    private var attempt = UUID.randomUUID(); private var requestID: String? = null
    fun bind(context: OwnerNetReviewContext?) { if (context != origin) { invalidate(); origin = context } }
    fun invalidate() { attempt = UUID.randomUUID(); origin = null; requestID = null; mutable.value = OwnerNetReviewState() }
    private fun begin(): UUID? {
        if (origin == null || current() != origin || mutable.value.busy) return null
        attempt = UUID.randomUUID(); return attempt
    }
    private fun accepts(ticket: UUID) = origin != null && current() == origin && attempt == ticket
    suspend fun load() {
        val ticket = begin() ?: return; mutable.value = OwnerNetReviewState(phase = OwnerNetReviewPhase.Loading); requestID = null
        try {
            val result = service.reports(); currentCoroutineContext().ensureActive()
            if (!accepts(ticket)) return
            check(result.schemaVersion == 1)
            if (result.status == "unavailable") { mutable.value = OwnerNetReviewState(phase = OwnerNetReviewPhase.Unavailable); return }
            val rows = requireNotNull(result.reports)
            check(result.status == "available" && result.limitedTo == 10 && rows.size <= 10 && rows.all { OwnerNetReview.hashValid(it.reportKey) } && rows.map { it.reportKey }.distinct().size == rows.size)
            mutable.value = OwnerNetReviewState(phase = OwnerNetReviewPhase.List, reports = rows)
        } catch (_: Exception) { if (accepts(ticket)) mutable.value = OwnerNetReviewState(phase = OwnerNetReviewPhase.Failed) }
    }
    suspend fun inspect(key: String) {
        if (mutable.value.reports.none { it.reportKey == key }) return
        val ticket = begin() ?: return; requestID = null
        mutable.value = mutable.value.copy(phase = OwnerNetReviewPhase.Loading, review = null, pooled = false, notPayout = false)
        try {
            val review = service.inspect(key); currentCoroutineContext().ensureActive()
            if (!accepts(ticket)) return
            check(review.valid && review.reportKey == key && review.fresh(now()))
            mutable.value = mutable.value.copy(phase = OwnerNetReviewPhase.Review, review = review); requestID = UUID.randomUUID().toString()
        } catch (_: Exception) { if (accepts(ticket)) mutable.value = mutable.value.copy(phase = OwnerNetReviewPhase.Failed) }
    }
    fun acknowledge(pooled: Boolean, notPayout: Boolean) {
        if (current() == origin && mutable.value.phase == OwnerNetReviewPhase.Review) mutable.value = mutable.value.copy(pooled = pooled, notPayout = notPayout)
    }
    val canApprove: Boolean get() = mutable.value.let {
        origin != null && current() == origin && it.phase == OwnerNetReviewPhase.Review && it.pooled && it.notPayout && it.review?.status == "ready" && it.review.fresh(now())
    }
    suspend fun approve() {
        if (mutable.value.phase == OwnerNetReviewPhase.Review && mutable.value.review?.fresh(now()) == false) {
            mutable.value = mutable.value.copy(phase = OwnerNetReviewPhase.Expired, pooled = false, notPayout = false); return
        }
        if (!canApprove) return
        val review = mutable.value.review ?: return; val id = requestID ?: return; val ticket = begin() ?: return
        val payload = OwnerNetApproval(review.reportKey, requireNotNull(review.reportHash), requireNotNull(review.policyHash),
            requireNotNull(review.aiPolicyHash), requireNotNull(review.policyRevision), review.reviewedAtMillis, id)
        mutable.value = mutable.value.copy(phase = OwnerNetReviewPhase.Submitting)
        try {
            val result = service.approve(payload); currentCoroutineContext().ensureActive()
            if (!accepts(ticket)) return
            check(result.schemaVersion == 1 && result.reportKey == review.reportKey && result.requestId == id && !result.credited &&
                result.status in listOf("approved_for_pooled_financing", "already_approved"))
            mutable.value = mutable.value.copy(phase = OwnerNetReviewPhase.Confirmed, pooled = false, notPayout = false)
        } catch (_: Exception) { if (accepts(ticket)) mutable.value = mutable.value.copy(phase = OwnerNetReviewPhase.NeedsCheck, pooled = false, notPayout = false) }
    }
}
