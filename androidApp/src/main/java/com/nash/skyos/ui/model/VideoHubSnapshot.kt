package com.nash.skyos.ui.model

/** Snapshot authority is not a claim that an external provider will permit playback. */
data class VideoHubSnapshot(val videos: List<VideoHubItem>, val isAuthoritative: Boolean)
