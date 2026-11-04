package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.ui.model.ArtistVideoCatalogSnapshot
import com.nash.skyos.ui.viewmodel.ArtistVideoCatalogViewModel

internal data class ArtistVideoCatalogBinding(val snapshot: ArtistVideoCatalogSnapshot, val retry: () -> Unit)

/** A supplied snapshot returns before constructing any default observer-owning ViewModel. */
@Composable
internal fun artistVideoCatalogBinding(provided: ArtistVideoCatalogSnapshot?, model: ArtistVideoCatalogViewModel?,
    onRetry: (() -> Unit)?): ArtistVideoCatalogBinding {
    if (provided != null) return ArtistVideoCatalogBinding(provided, onRetry ?: {})
    val owner = model ?: viewModel<ArtistVideoCatalogViewModel>()
    val videos by owner.videos.collectAsStateWithLifecycle()
    val loading by owner.isLoading.collectAsStateWithLifecycle()
    val failed by owner.loadFailed.collectAsStateWithLifecycle()
    return ArtistVideoCatalogBinding(ArtistVideoCatalogSnapshot(videos, loading, failed, 0), owner::reload)
}
