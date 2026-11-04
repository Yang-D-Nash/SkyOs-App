package com.nash.skyos.ui.component

/** Dialog actions can await one bounded capture without owning a WebView or provider state. */
class YouTubeResumeActions {
    internal var controller: YouTubeResumeController? = null
    suspend fun captureAndPause() { controller?.captureAndPause() }
}
