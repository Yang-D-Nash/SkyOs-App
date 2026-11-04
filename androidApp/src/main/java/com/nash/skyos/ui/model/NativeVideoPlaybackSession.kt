package com.nash.skyos.ui.model

/** Native transport inspection only. No URL is loaded, sought or played by the checkpoint owner. */
interface NativeVideoPositionSource {
    fun workID(): String?
    fun source(): String?
    fun positionMillis(): Long
    fun completed(): Boolean
}

class NativeVideoPlaybackSession(private val checkpoint: NativeVideoPlaybackCheckpoint,
    private val player: NativeVideoPositionSource, private val currentEpoch: () -> Long) {
    private var token: NativeVideoPlaybackCheckpoint.Token? = null
    private val boundEpoch = currentEpoch()
    private var closed = false

    fun activate(workID: String, source: String): Long? {
        if (closed || currentEpoch() != boundEpoch) return null
        capture()
        val next = checkpoint.activate(workID, source, boundEpoch) ?: return null
        token = next
        return checkpoint.position(next, currentEpoch())
    }
    fun capture(): Boolean {
        val current = token ?: return false
        if (closed || currentEpoch() != boundEpoch || player.workID() != current.identity.workID || player.source() != current.identity.source) return false
        return checkpoint.record(current, if (player.completed()) 0 else player.positionMillis(), currentEpoch())
    }
    fun close() {
        if (closed) return
        capture()
        closed = true
        token = null
    }
}
