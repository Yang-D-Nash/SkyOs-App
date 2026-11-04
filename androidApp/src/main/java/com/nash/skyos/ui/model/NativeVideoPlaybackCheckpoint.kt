package com.nash.skyos.ui.model

/** One memory-only native-video checkpoint. It is never a song time or a multi-item viewing history. */
class NativeVideoPlaybackCheckpoint {
    data class Identity(val workID: String, val source: String, val accountEpoch: Long)
    data class Token(val generation: Long, val identity: Identity)
    private var generation = 0L
    private var active: Token? = null
    private var milliseconds = 0L

    fun activate(workID: String, source: String, accountEpoch: Long): Token? {
        if (workID.isBlank() || source.isBlank()) return null
        val identity = Identity(workID, source, accountEpoch)
        if (active?.identity != identity) milliseconds = 0
        return Token(++generation, identity).also { active = it }
    }
    fun position(token: Token, currentEpoch: Long): Long? =
        milliseconds.takeIf { active == token && token.identity.accountEpoch == currentEpoch }

    fun record(token: Token, positionMillis: Long, currentEpoch: Long): Boolean {
        if (active != token || token.identity.accountEpoch != currentEpoch || positionMillis < 0) return false
        milliseconds = positionMillis
        return true
    }
    fun invalidate() { generation++; active = null; milliseconds = 0 }
}
