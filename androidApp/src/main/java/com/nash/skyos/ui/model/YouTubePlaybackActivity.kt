package com.nash.skyos.ui.model

/** Native pause intent stays disarmed until its own validated capture replies; samples are not play intents. */
class YouTubePlaybackActivity {
    enum class Transition { None, Activate, Deactivate }
    var isActive = false
        private set
    var pendingRequestID: String? = null
        private set

    fun beginPause(requestID: String) {
        pendingRequestID = requestID
        isActive = false
    }

    fun acknowledge(requestID: String?, state: YouTubePlaybackCheckpoint.State): Boolean {
        if (requestID == null || requestID != pendingRequestID || state !in setOf(
                YouTubePlaybackCheckpoint.State.Ready, YouTubePlaybackCheckpoint.State.Paused,
                YouTubePlaybackCheckpoint.State.Ended)) return false
        pendingRequestID = null
        return true
    }

    fun accepts(state: YouTubePlaybackCheckpoint.State): Boolean =
        state != YouTubePlaybackCheckpoint.State.Playing || pendingRequestID == null

    fun observeAccepted(state: YouTubePlaybackCheckpoint.State): Transition {
        if (!accepts(state)) return Transition.None
        // Ready also represents provider buffering; it must not drop ownership of an ongoing play intent.
        if (state == YouTubePlaybackCheckpoint.State.Ready) return Transition.None
        val next = state == YouTubePlaybackCheckpoint.State.Playing
        if (next == isActive) return Transition.None
        isActive = next
        return if (next) Transition.Activate else Transition.Deactivate
    }
}
