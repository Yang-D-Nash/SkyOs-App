package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.media3.common.Player
import com.nash.skyos.data.MediaPlaybackArbitrator

/** Scoped native playback ownership. The caller still owns source, account and final transport disposal. */
@Composable
internal fun NativeVideoMediaOwnershipLifecycle(player: Player, ownerKey: Any, isCurrent: () -> Boolean,
    capture: () -> Unit, isMediaVisible: Boolean = true) {
    val lifecycle = LocalLifecycleOwner.current.lifecycle
    key(player, ownerKey, lifecycle) {
        // A replaced owner must never inherit the new owner's capture/current callbacks before disposal.
        val currentContext by rememberUpdatedState(isCurrent)
        val currentCapture by rememberUpdatedState(capture)
        val visible by rememberUpdatedState(isMediaVisible)
        val observer = remember {
            NativeVideoMediaOwnershipObserver({ player.playWhenReady }, { player.isPlaying },
                { player.playbackState }, { player.playerError != null }, { currentContext() }, { visible },
                { currentCapture() }, player::pause)
        }
        DisposableEffect(observer, lifecycle) {
            val lifecycleObserver = LifecycleEventObserver { _, event ->
                when (event) {
                    Lifecycle.Event.ON_RESUME -> observer.setForeground(true)
                    Lifecycle.Event.ON_PAUSE, Lifecycle.Event.ON_STOP, Lifecycle.Event.ON_DESTROY -> observer.setForeground(false)
                    else -> Unit
                }
            }
            observer.setForeground(lifecycle.currentState.isAtLeast(Lifecycle.State.RESUMED))
            player.addListener(observer)
            observer.attach()
            lifecycle.addObserver(lifecycleObserver)
            onDispose { observer.close(); lifecycle.removeObserver(lifecycleObserver); player.removeListener(observer) }
        }
        SideEffect { observer.synchronize() }
    }
}

/** Actual Media3 listener, testable through readonly memory ports; it never starts or resumes playback. */
internal class NativeVideoMediaOwnershipObserver(private val currentPlayWhenReady: () -> Boolean,
    private val currentIsPlaying: () -> Boolean, private val currentPlaybackState: () -> Int,
    private val currentHasError: () -> Boolean, private val isCurrent: () -> Boolean,
    private val isVisible: () -> Boolean, private val capture: () -> Unit, private val pause: () -> Unit,
    private val arbitration: MediaPlaybackArbitrator = MediaPlaybackArbitrator.shared) : Player.Listener {
    private var registration: MediaPlaybackArbitrator.Registration? = null
    private var closed = false
    private var pendingPause = false
    private var issuingPause = false
    private var foreground = true

    fun setForeground(value: Boolean) {
        if (closed) return
        foreground = value
        synchronize()
    }

    fun attach() {
        if (closed || registration != null) return
        registration = arbitration.register(::captureAndPause)
        synchronize()
    }

    fun synchronize() {
        val owner = registration ?: return
        if (closed) return
        if (!isCurrent()) { owner.deactivate(); return }
        if (pendingPause) {
            if (currentPlayWhenReady() || currentIsPlaying()) return
            pendingPause = false
        }
        if (!foreground || !isVisible()) {
            if (currentPlayWhenReady() || currentIsPlaying()) captureAndPause() else owner.deactivate()
            return
        }
        if (currentHasError() || currentPlaybackState() !in setOf(Player.STATE_BUFFERING, Player.STATE_READY) ||
            !currentPlayWhenReady()) {
            owner.deactivate()
            return
        }
        // Desired playback includes buffering; merely loading a paused selection does not claim ownership.
        owner.activate()
    }

    private fun captureAndPause() {
        if (closed || issuingPause || !isCurrent()) return
        pendingPause = true
        registration?.deactivate()
        issuingPause = true
        try {
            capture()
            if (!closed && isCurrent()) pause()
        }
        finally {
            issuingPause = false
            if (!closed && isCurrent() && !currentPlayWhenReady() && !currentIsPlaying()) pendingPause = false
        }
    }

    override fun onEvents(player: Player, events: Player.Events) { synchronize() }
    override fun onIsPlayingChanged(isPlaying: Boolean) {
        if (!closed && isPlaying == currentIsPlaying()) synchronize()
    }
    override fun onPlayWhenReadyChanged(playWhenReady: Boolean, reason: Int) {
        if (!closed && playWhenReady == currentPlayWhenReady()) synchronize()
    }
    override fun onPlaybackStateChanged(playbackState: Int) {
        if (!closed && playbackState == currentPlaybackState()) synchronize()
    }

    fun close() {
        if (closed) return
        closed = true
        registration?.close(); registration = null
    }
}
