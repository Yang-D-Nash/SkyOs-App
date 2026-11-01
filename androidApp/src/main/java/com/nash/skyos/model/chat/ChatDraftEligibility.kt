package com.nash.skyos.model.chat

/** UI eligibility only; no permission grant, request dispatch or execution confirmation. */
object ChatDraftEligibility {
    fun support(title: String, details: String, busy: Boolean): Boolean =
        !busy && title.isNotBlank() && title.length <= 120 && details.isNotBlank() && details.length <= 2000

    fun operationReason(note: String, busy: Boolean): Boolean =
        !busy && note.isNotBlank() && note.length <= 300
}
