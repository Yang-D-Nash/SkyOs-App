package com.nash.skyos.ui.model

/** Local selection only; a busy or unresolved checkout owns its frozen selection. */
object CartMutationPolicy {
    fun canEdit(restoring: Boolean, needsReview: Boolean, submitting: Boolean,
        recovering: Boolean, pendingCheckout: Boolean): Boolean =
        !restoring && !needsReview && !submitting && !recovering && !pendingCheckout

    /** Bound before addition so even a malformed/extreme delta cannot overflow Int. */
    fun nextQuantity(current: Int, delta: Int): Int =
        (current.coerceIn(1, 10) + delta.coerceIn(-10, 10)).coerceIn(1, 10)
}
