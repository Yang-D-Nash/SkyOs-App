package com.nash.skyos.ui.model

/** Adapter boundary: provider-controlled related clips remain playable, but cannot write this clip's time. */
class YouTubePlaybackObservation(private val session: YouTubePlaybackSession,
    private val lease: YouTubePlaybackCheckpoint.Lease) {
    enum class Outcome { Invalid, Duplicate, HiddenPlaying, Untracked, Accepted, Ignored }
    private var observedSequence = 0L

    fun receive(message: YouTubePlaybackMessage, visible: Boolean): Outcome {
        if (!message.matches(lease) || !session.isCurrent(lease)) return Outcome.Invalid
        if (message.sample.sequence <= observedSequence) return Outcome.Duplicate
        observedSequence = message.sample.sequence
        if (!visible && message.sample.state == YouTubePlaybackCheckpoint.State.Playing) return Outcome.HiddenPlaying
        if (!message.tracked) return Outcome.Untracked
        return if (session.receive(message.sample, lease)) Outcome.Accepted else Outcome.Ignored
    }
}
