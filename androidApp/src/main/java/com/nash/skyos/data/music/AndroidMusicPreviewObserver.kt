package com.nash.skyos.data.music

import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import com.nash.skyos.ui.model.MusicPreviewEvent

/** Actual transport listener with readonly ports; callbacks never authorize a new play request. */
internal class AndroidMusicPreviewObserver(private val isCurrent: () -> Boolean,
    private val currentIsPlaying: () -> Boolean, private val currentPlayWhenReady: () -> Boolean,
    private val currentState: () -> Int, private val currentSuppression: () -> Int,
    private val currentError: () -> Any?, private val emit: (MusicPreviewEvent) -> Unit,
    private val waiting: () -> Unit, private val playing: () -> Unit, private val pause: () -> Unit) : Player.Listener {
    private var closed = false
    private var stopping = false
    private fun current(): Boolean = !closed && isCurrent()

    private fun stop(event: MusicPreviewEvent) {
        if (!current() || stopping) return
        stopping = true
        try {
            // The session can capture its position first; the transport still pauses if it ignores the event.
            emit(event)
            if (current()) pause()
        } finally { stopping = false }
    }

    override fun onIsPlayingChanged(isPlaying: Boolean) {
        if (!current() || !isPlaying || !currentIsPlaying() || !currentPlayWhenReady() ||
            currentState() != Player.STATE_READY || currentSuppression() != Player.PLAYBACK_SUPPRESSION_REASON_NONE ||
            currentError() != null) return
        playing(); emit(MusicPreviewEvent.Playing)
    }

    override fun onPlaybackStateChanged(playbackState: Int) {
        if (!current() || playbackState != currentState()) return
        when (playbackState) {
            Player.STATE_BUFFERING -> if (currentPlayWhenReady() && currentError() == null) {
                emit(MusicPreviewEvent.Loading)
                if (current()) waiting()
            }
            Player.STATE_ENDED -> { playing(); stop(MusicPreviewEvent.Ended) }
            else -> Unit
        }
    }

    override fun onPlayWhenReadyChanged(playWhenReady: Boolean, reason: Int) {
        if (current() && !playWhenReady && !currentPlayWhenReady()) stop(MusicPreviewEvent.Paused)
    }

    override fun onPlaybackSuppressionReasonChanged(playbackSuppressionReason: Int) {
        if (current() && playbackSuppressionReason != Player.PLAYBACK_SUPPRESSION_REASON_NONE &&
            playbackSuppressionReason == currentSuppression()) stop(MusicPreviewEvent.Paused)
    }

    override fun onPlayerError(error: PlaybackException) { onTransportError(error) }

    fun onTransportError(error: Any) {
        if (current() && currentError() === error) stop(MusicPreviewEvent.Failed)
    }

    fun timeout() {
        if (current() && currentPlayWhenReady() && currentState() == Player.STATE_BUFFERING) stop(MusicPreviewEvent.Failed)
    }

    fun close() { closed = true }
}
