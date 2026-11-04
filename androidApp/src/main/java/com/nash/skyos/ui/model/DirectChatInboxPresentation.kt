package com.nash.skyos.ui.model

/** Presentation only, after the caller has confirmed a loaded inbox window. */
internal enum class DirectChatInboxPresentation {
    Working, Unavailable, NoResults, Empty;

    val canClearSearch: Boolean get() = this == NoResults
    fun canCompose(allowed: Boolean): Boolean = this == Empty && allowed

    companion object {
        fun resolve(busy: Boolean, failed: Boolean, searching: Boolean): DirectChatInboxPresentation = when {
            busy -> Working
            failed -> Unavailable
            searching -> NoResults
            else -> Empty
        }
    }
}
