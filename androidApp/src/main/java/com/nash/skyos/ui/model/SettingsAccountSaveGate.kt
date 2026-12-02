package com.nash.skyos.ui.model

/** UI operation identity only. Canonical account/epoch validity is supplied by the caller. */
class SettingsAccountSaveGate {
    @ConsistentCopyVisibility
    data class Attempt internal constructor(internal val token: Long)
    private var sequence = 0L
    private var active: Attempt? = null

    fun begin(isBusy: Boolean, contextIsCurrent: Boolean): Attempt? {
        if (isBusy || !contextIsCurrent || active != null) return null
        return Attempt(++sequence).also { active = it }
    }

    fun accepts(attempt: Attempt, contextIsCurrent: Boolean): Boolean =
        active == attempt && contextIsCurrent

    fun finish(attempt: Attempt): Boolean {
        if (active != attempt) return false
        active = null
        return true
    }

    fun reset() { active = null }
}
