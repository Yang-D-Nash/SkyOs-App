package com.nash.skyos.data

import com.nash.skyos.ui.model.VideoHubSnapshot

/** Optional capability. Legacy injected observers do not claim server-confirmed absence. */
interface VideoHubSnapshotObserving {
    fun observeVideoSnapshots(isAdmin: Boolean, onChange: (Result<VideoHubSnapshot>) -> Unit): () -> Unit
}

/** Production capability, preserving VideoHubService's existing injectable legacy interface. */
class FirebaseVideoHubService : VideoHubService(), VideoHubSnapshotObserving {
    override fun observeVideoSnapshots(isAdmin: Boolean, onChange: (Result<VideoHubSnapshot>) -> Unit): () -> Unit =
        observeSnapshots(isAdmin, onChange)
}
