package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.media3.common.Player

/** End/manual-pause disarms an already requested foreground film; initialization never invents intent. */
@Composable
internal fun OneShotMediaPlaybackLifecycle(player: Player, ownerKey: Any,
    isCurrent: () -> Boolean, onStopped: () -> Unit) {
    key(player, ownerKey) {
        val currentContext by rememberUpdatedState(isCurrent)
        val currentStopped by rememberUpdatedState(onStopped)
        val observer = remember { OneShotMediaPlaybackObserver({ player.playWhenReady }, { player.playbackState },
            { currentContext() }, { currentStopped() }) }
        NativeVideoInterruptionLifecycle(player, ownerKey, isCurrent) { currentStopped() }
        DisposableEffect(observer) {
            player.addListener(observer)
            observer.synchronize()
            onDispose { observer.close(); player.removeListener(observer) }
        }
    }
}

/** Actual listener and intent port; no player construction, Play, seek, persistence or server calls. */
internal class OneShotMediaPlaybackObserver(private val currentPlayWhenReady: () -> Boolean,
    private val currentState: () -> Int, private val isCurrent: () -> Boolean,
    private val stopped: () -> Unit) : Player.Listener {
    private var armed = false
    private var closed = false
    fun synchronize() {
        if (!closed && isCurrent() && currentPlayWhenReady() &&
            currentState() in setOf(Player.STATE_BUFFERING, Player.STATE_READY)) armed = true
    }
    private fun disarm() { if (armed) { armed = false; stopped() } }
    override fun onPlayWhenReadyChanged(playWhenReady: Boolean, reason: Int) {
        if (closed || !isCurrent() || playWhenReady != currentPlayWhenReady()) return
        if (playWhenReady) synchronize() else disarm()
    }
    override fun onPlaybackStateChanged(playbackState: Int) {
        if (closed || !isCurrent() || playbackState != currentState()) return
        if (playbackState == Player.STATE_ENDED) disarm() else synchronize()
    }
    fun close() { closed = true; armed = false }
}
