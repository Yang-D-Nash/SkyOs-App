package com.nash.skyos.ui.model

/** UI admission only. It cannot decide whether an order exists or a payment succeeded. */
data class CartReviewSubmissionState(
    val contextID: String,
    val phase: Phase = Phase.Ready,
    private val attemptID: String? = null,
) {
    enum class Phase { Ready, Submitting, NeedsReview, Completed }
    val canConfirm: Boolean get() = phase == Phase.Ready && contextID.isNotEmpty()
    val canDismiss: Boolean get() = phase != Phase.Submitting
    val isSubmitting: Boolean get() = phase == Phase.Submitting
    val requiresReview: Boolean get() = phase == Phase.NeedsReview

    fun start(attemptID: String): CartReviewSubmissionState? =
        if (canConfirm && attemptID.isNotBlank()) copy(phase = Phase.Submitting, attemptID = attemptID) else null

    fun finish(contextID: String, attemptID: String, completed: Boolean): CartReviewSubmissionState? =
        if (this.contextID == contextID && phase == Phase.Submitting && this.attemptID == attemptID)
            copy(phase = if (completed) Phase.Completed else Phase.NeedsReview, attemptID = null) else null

    fun invalidate(): CartReviewSubmissionState = copy(phase = Phase.NeedsReview, attemptID = null)
}
