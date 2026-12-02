package com.nash.skyos.ui.model

/** Actual transport flags only. Ready is never confirmation that playback started. */
enum class YouTubePlayerLoadPresentation {
    Loading, Slow, Failed, Ready;
    val showsRecovery: Boolean get() = this == Failed || this == Slow
    companion object {
        fun resolve(loading: Boolean, slow: Boolean, failed: Boolean): YouTubePlayerLoadPresentation = when {
            failed -> Failed
            !loading -> Ready
            slow -> Slow
            else -> Loading
        }
    }
}
