package com.nash.skyos.ui.model

/** Local editor state only; confirmation is supplied by the injected command. */
internal data class ArtistPageDeletionState(
    val generation: Long = 0, val pending: Attempt? = null, val confirmed: Boolean = false, val failed: Boolean = false,
    private val confirmedSource: Attempt? = null,
) {
    data class Attempt(val token: Long, val documentID: String, val fingerprint: String?)
    val allowsEditing: Boolean get() = pending == null && !confirmed
    fun starting(documentID: String, allowed: Boolean, saveBusy: Boolean, fingerprint: String? = null): ArtistPageDeletionState =
        if (!allowed || saveBusy || !allowsEditing || documentID.isBlank()) this
        else copy(generation = generation + 1, pending = Attempt(generation + 1, documentID, fingerprint), failed = false)
    fun finished(attempt: Attempt, succeeded: Boolean, targetStillMatches: Boolean = true): ArtistPageDeletionState =
        if (pending != attempt) this else copy(pending = null, confirmed = succeeded && targetStillMatches,
            confirmedSource = if (succeeded && targetStillMatches) attempt else null, failed = !succeeded || !targetStillMatches)
    fun observing(id: String, exists: Boolean, fingerprint: String?): ArtistPageDeletionState =
        if (confirmed && confirmedSource != null && !receiptMatches(confirmedSource, id, exists, fingerprint))
            copy(confirmed = false, confirmedSource = null, failed = true) else this
    fun invalidating(): ArtistPageDeletionState = ArtistPageDeletionState(generation = generation + 1)
    companion object {
        fun receiptMatches(attempt: Attempt, currentID: String, currentExists: Boolean, currentFingerprint: String?): Boolean =
            attempt.documentID == currentID && (!currentExists || (attempt.fingerprint != null && attempt.fingerprint == currentFingerprint))
    }
}
