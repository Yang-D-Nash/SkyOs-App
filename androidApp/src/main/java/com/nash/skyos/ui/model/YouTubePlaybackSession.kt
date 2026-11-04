package com.nash.skyos.ui.model

/** Every access checks the canonical generation, including callbacks arriving before UI recomposition. */
class YouTubePlaybackSession(private val currentEpoch: () -> Long) {
    private val checkpoint = YouTubePlaybackCheckpoint()
    private fun synchronizeAccount() { checkpoint.bindAccount(currentEpoch()) }
    fun begin(videoID: String, token: String): YouTubePlaybackCheckpoint.Lease? {
        synchronizeAccount()
        return checkpoint.begin(videoID, token)
    }
    fun isCurrent(lease: YouTubePlaybackCheckpoint.Lease): Boolean {
        synchronizeAccount()
        return checkpoint.isCurrent(lease)
    }
    fun receive(sample: YouTubePlaybackCheckpoint.Sample, lease: YouTubePlaybackCheckpoint.Lease): Boolean {
        synchronizeAccount()
        return checkpoint.receive(sample, lease)
    }
    fun close(lease: YouTubePlaybackCheckpoint.Lease) {
        synchronizeAccount()
        checkpoint.close(lease)
    }
    fun bindCurrentAccount() = synchronizeAccount()
    fun savedPosition(videoID: String): Double? {
        synchronizeAccount()
        return checkpoint.savedPosition(videoID)
    }
    val count: Int get() { synchronizeAccount(); return checkpoint.count }
}
