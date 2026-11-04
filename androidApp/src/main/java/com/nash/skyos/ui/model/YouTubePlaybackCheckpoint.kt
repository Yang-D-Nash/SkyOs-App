package com.nash.skyos.ui.model

/** Bounded, account-local RAM only. Provider IDs, not titles/tracking URLs, identify YouTube work. */
class YouTubePlaybackCheckpoint {
    data class Lease(val videoID: String, val token: String, val epoch: Long, val startSeconds: Double)
    enum class State { Ready, Playing, Paused, Ended, Error }
    data class Sample(val sequence: Long, val state: State, val seconds: Double? = null, val duration: Double? = null)
    private data class Entry(var seconds: Double? = null, var token: String? = null,
        var sequence: Long = 0, var played: Boolean = false, var active: Boolean = false, var failed: Boolean = false)
    private val entries = linkedMapOf<String, Entry>()
    private var epoch = 0L
    val count: Int get() = entries.size

    fun bindAccount(value: Long) {
        if (epoch != value) { entries.clear(); epoch = value }
    }
    fun reset() { entries.clear(); epoch += 1 }

    fun begin(videoID: String, token: String): Lease? {
        if (!Regex("[A-Za-z0-9_-]{11}").matches(videoID) || token.isEmpty() || token.length > 128 ||
            token.any { it.code !in 33..126 }) return null
        if (entries[videoID]?.token == token) return null
        val entry = entries.remove(videoID) ?: Entry()
        entry.token = token; entry.sequence = 0; entry.played = false; entry.active = true; entry.failed = false
        entries[videoID] = entry
        while (entries.size > 12) entries.remove(entries.keys.first())
        return Lease(videoID, token, epoch, entry.seconds ?: 0.0)
    }

    fun isCurrent(lease: Lease): Boolean = lease.epoch == epoch && entries[lease.videoID]?.let {
        it.active && it.token == lease.token } == true
    fun savedPosition(videoID: String): Double? = entries[videoID]?.seconds

    fun receive(sample: Sample, lease: Lease): Boolean {
        if (!isCurrent(lease) || sample.sequence !in 1..2_147_483_647L ||
            listOfNotNull(sample.seconds, sample.duration).any { !it.isFinite() || it !in 0.0..86_400.0 }) return false
        val entry = entries.getValue(lease.videoID)
        if (entry.failed || sample.sequence <= entry.sequence) return false
        entry.sequence = sample.sequence
        if (sample.state in setOf(State.Paused, State.Ended) && !entry.played) return false
        if (sample.state == State.Playing) entry.played = true
        if (sample.state == State.Error) entry.failed = true
        val position = when (sample.state) {
            State.Playing, State.Paused -> sample.seconds
            State.Ended -> 0.0
            State.Ready, State.Error -> null
        }
        if (position != null) {
            entry.seconds = position
            entries.remove(lease.videoID); entries[lease.videoID] = entry
        }
        return true
    }

    fun close(lease: Lease) {
        if (isCurrent(lease)) entries.getValue(lease.videoID).active = false
    }
}
