package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.media3.common.Player

/** Disarms these foreground video owners only; focus returning is never an implicit play request. */
@Composable
internal fun NativeVideoInterruptionLifecycle(player: Player, ownerKey: Any = player,
    isCurrent: () -> Boolean = { true }, capture: () -> Unit) {
    key(player, ownerKey) {
        val currentCapture by rememberUpdatedState(capture)
        val currentContext by rememberUpdatedState(isCurrent)
        val listener = remember { NativeVideoInterruptionObserver({ player.playbackSuppressionReason }, { player.playWhenReady },
            { currentCapture() }, player::pause, { currentContext() }) }
        DisposableEffect(listener) {
            player.addListener(listener)
            onDispose { listener.close(); player.removeListener(listener) }
        }
    }
}

/** The actual listener is testable with memory callbacks, without constructing a native player. */
internal class NativeVideoInterruptionObserver(private val currentSuppression: () -> Int,
    private val currentPlayWhenReady: () -> Boolean, private val capture: () -> Unit, private val pause: () -> Unit,
    private val isCurrent: () -> Boolean = { true }) : Player.Listener {
    private var closed = false
    private var stopping = false
    private fun current(): Boolean = !closed && isCurrent()
    private fun interrupt() {
        if (!current() || stopping) return
        stopping = true
        try { capture(); if (current()) pause() } finally { stopping = false }
    }
    override fun onPlaybackSuppressionReasonChanged(playbackSuppressionReason: Int) {
        if (current() && playbackSuppressionReason != Player.PLAYBACK_SUPPRESSION_REASON_NONE &&
            currentSuppression() == playbackSuppressionReason) interrupt()
    }
    override fun onPlayWhenReadyChanged(playWhenReady: Boolean, reason: Int) {
        if (current() && !playWhenReady && !currentPlayWhenReady() && (reason == Player.PLAY_WHEN_READY_CHANGE_REASON_AUDIO_FOCUS_LOSS ||
                reason == Player.PLAY_WHEN_READY_CHANGE_REASON_AUDIO_BECOMING_NOISY)) interrupt()
    }
    fun close() { closed = true }
}
