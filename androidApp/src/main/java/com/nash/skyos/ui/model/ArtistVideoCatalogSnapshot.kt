package com.nash.skyos.ui.model

/** Read-only loaded public catalog supplied by an existing feature owner; no observer, cache or provider API. */
data class ArtistVideoCatalogSnapshot(
    val videos: List<VideoHubItem>, val isLoading: Boolean, val failed: Boolean, val revision: Long,
)
