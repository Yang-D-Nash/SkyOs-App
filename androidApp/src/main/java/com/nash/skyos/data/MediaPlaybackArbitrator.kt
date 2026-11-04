package com.nash.skyos.data

/** Main-thread in-app handoff only. Does not request platform focus, start or resume any player. */
class MediaPlaybackArbitrator {
    companion object { val shared = MediaPlaybackArbitrator() }
    private val pauses = linkedMapOf<Any, () -> Unit>()
    private var active: Any? = null

    fun register(pause: () -> Unit): Registration {
        val key = Any()
        pauses[key] = pause
        return Registration(key)
    }

    inner class Registration internal constructor(private val key: Any) {
        fun activate() {
            if (!pauses.containsKey(key) || active === key) return
            val previous = active
            active = key
            previous?.let { pauses[it]?.invoke() }
        }
        fun deactivate() { if (active === key) active = null }
        fun close() { deactivate(); pauses.remove(key) }
    }
}
