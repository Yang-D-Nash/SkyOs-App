package com.nash.skyos.ui.component

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.systemBarsPadding
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.key
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.nash.skyos.data.ArtistPageUi
import com.nash.skyos.ui.screen.ArtistPageScreen
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R
import com.nash.skyos.ui.model.ArtistVideoCatalogSnapshot

/** The source browser stays mounted. Only the Artist's guarded back action dismisses a valid target. */
@Composable
internal fun VideoArtistDestinationHost(presentation: VideoArtistPresentation, pages: List<ArtistPageUi>,
    snapshot: ArtistVideoCatalogSnapshot, onRetry: () -> Unit) {
    val handoff = presentation.active ?: return
    val target = pages.singleOrNull { !it.isPlaceholder && it.slug == handoff.pageID }
    DisposableEffect(handoff.id) { onDispose { presentation.close(handoff.id) } }
    LaunchedEffect(handoff.id, target == null) { if (target == null) presentation.pauseUnavailable(handoff.id) }
    Dialog(onDismissRequest = {}, properties = DialogProperties(usePlatformDefaultWidth = false,
        dismissOnBackPress = false, dismissOnClickOutside = false, decorFitsSystemWindows = false)) {
        if (target == null) {
            ArtistMediaUnavailable { presentation.close(handoff.id) }
        } else key(handoff.id) {
            ArtistPageScreen(artistName = target.artistName, brand = target.brand, boundPageID = target.slug,
                videoSnapshot = snapshot, onRetryVideos = { if (presentation.active?.id == handoff.id) onRetry() },
                heroAutoplayAllowed = false, onBack = { presentation.close(handoff.id) })
        }
    }
}

@Composable
internal fun ArtistMediaUnavailable(onBack: () -> Unit) {
    BackHandler(onBack = onBack)
    Box(Modifier.fillMaxSize().skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Music)
        .systemBarsPadding().padding(16.dp)) {
        SkydownPremiumStatePanel(title = stringResource(R.string.artist_media_unavailable_title),
            body = stringResource(R.string.artist_media_unavailable_body),
            actionLabel = stringResource(R.string.artist_media_back_to_videos), onAction = onBack)
    }
}
