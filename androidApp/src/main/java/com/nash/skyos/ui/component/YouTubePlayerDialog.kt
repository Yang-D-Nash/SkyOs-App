package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.systemBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.MoreVert
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import kotlinx.coroutines.delay
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.heading
import androidx.compose.material3.TextButton
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.resolveYouTubeEmbedUrl
import com.nash.skyos.data.resolveYouTubeExternalUrl
import com.nash.skyos.ui.model.VideoYouTubeItem

@Composable
fun YouTubePlayerDialog(
    item: VideoYouTubeItem,
    onDismiss: () -> Unit,
    onOpenExternal: (String) -> Unit,
) {
    val musicPreview = rememberMusicPreviewSession()
    LaunchedEffect(item.id, item.url) { musicPreview.pause() }
    val embedUrl = androidx.compose.runtime.remember(item.url) { resolveYouTubeEmbedUrl(item.url) }
    val externalUrl = remember(item.url) { resolveYouTubeExternalUrl(item.url) }
    val playerIdentity = item.id to item.url
    val currentPlayerIdentity by rememberUpdatedState(playerIdentity)
    var reloadGeneration by remember(playerIdentity) { mutableIntStateOf(0) }
    var loadState by remember(playerIdentity) { mutableStateOf(EmbeddedMediaLoadState.Loading) }
    var moreMenu by remember(playerIdentity, reloadGeneration) { mutableStateOf(false) }
    fun reloadPlayer() {
        if (embedUrl == null) return
        moreMenu = false
        loadState = EmbeddedMediaLoadState.Loading
        reloadGeneration++
    }
    LaunchedEffect(playerIdentity, reloadGeneration, loadState) {
        if (embedUrl != null && loadState == EmbeddedMediaLoadState.Loading) {
            delay(20_000)
            loadState = EmbeddedMediaLoadState.Slow
        }
    }

    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false),
    ) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Video, includeScreenGradient = false)
                .systemBarsPadding()
                .padding(horizontal = SkydownUiTokens.screenHorizontalPadding, vertical = 8.dp),
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(stringResource(R.string.video_topbar_title), modifier = Modifier.weight(1f),
                    style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.onSurface)

                if (embedUrl != null) Box {
                    SkydownPremiumIconAction(
                        icon = Icons.Default.MoreVert,
                        contentDescription = stringResource(R.string.video_player_more),
                        onClick = { moreMenu = true },
                        accent = MaterialTheme.colorScheme.onSurface,
                        modifier = Modifier.testTag("video.player.more"),
                        size = 48.dp,
                        iconSize = 19.dp,
                    )
                    DropdownMenu(expanded = moreMenu, onDismissRequest = { moreMenu = false }) {
                        DropdownMenuItem(
                            text = { Text(stringResource(R.string.media_embed_reload)) },
                            onClick = ::reloadPlayer,
                            modifier = Modifier.testTag("video.player.menu.reload"),
                        )
                    }
                }
                SkydownPremiumIconAction(
                    icon = Icons.Default.Close,
                    contentDescription = stringResource(R.string.common_close),
                    onClick = onDismiss,
                    accent = MaterialTheme.colorScheme.onSurface,
                    modifier = Modifier.testTag("video.player.close"),
                    size = 48.dp,
                    iconSize = 19.dp,
                )
            }

            Column(Modifier.fillMaxWidth().weight(1f).verticalScroll(rememberScrollState())
                .padding(bottom = SkydownUiTokens.cardPadding),
                verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                    Text(item.title.ifBlank { "YouTube" }, modifier = Modifier.semantics { heading() },
                        style = MaterialTheme.typography.titleLarge,
                        color = MaterialTheme.colorScheme.onSurface)
                    if (item.highlight.isNotBlank() && item.highlight != item.subtitle) {
                        Text(item.highlight, style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                    if (item.subtitle.isNotBlank()) {
                        Text(item.subtitle, style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                }
                if (embedUrl != null) {
                    BoxWithConstraints(Modifier.fillMaxWidth()) {
                        val playerHeight = (maxWidth * 9f / 16f).coerceAtLeast(200.dp)
                        key(playerIdentity, reloadGeneration) {
                            val requestedIdentity = playerIdentity
                            val attempt = reloadGeneration
                            ExternalVideoWebPlayer(url = embedUrl,
                                modifier = Modifier.fillMaxWidth().height(playerHeight),
                                onLoadState = {
                                    if (requestedIdentity == currentPlayerIdentity && reloadGeneration == attempt) loadState = it
                                })
                        }
                    }
                    val status = when (loadState) {
                        EmbeddedMediaLoadState.Loading -> R.string.media_embed_loading
                        EmbeddedMediaLoadState.Failed -> R.string.media_embed_failed
                        EmbeddedMediaLoadState.Slow -> R.string.media_embed_slow
                        EmbeddedMediaLoadState.Ready -> null
                    }
                    status?.let { message ->
                        Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
                            verticalAlignment = Alignment.CenterVertically,
                            modifier = Modifier.semantics(mergeDescendants = true) { liveRegion = LiveRegionMode.Polite }) {
                            if (loadState == EmbeddedMediaLoadState.Loading || loadState == EmbeddedMediaLoadState.Slow) {
                                CircularProgressIndicator(Modifier.size(16.dp).clearAndSetSemantics {},
                                    color = MaterialTheme.colorScheme.onSurfaceVariant, strokeWidth = 2.dp)
                            }
                            Text(stringResource(message),
                                color = if (loadState == EmbeddedMediaLoadState.Failed) MaterialTheme.colorScheme.error
                                    else MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                    }
                    if (loadState == EmbeddedMediaLoadState.Failed || loadState == EmbeddedMediaLoadState.Slow) {
                        Text(stringResource(R.string.media_embed_restrictions),
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                        TextButton(onClick = ::reloadPlayer,
                            modifier = Modifier.heightIn(min = 48.dp).testTag("video.player.reload")) {
                            Text(stringResource(R.string.media_embed_reload))
                        }
                    }
                } else {
                    Text(
                        text = stringResource(R.string.youtube_player_unavailable),
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                    )
                }

                if (externalUrl != null) TextButton(
                    onClick = {
                        onDismiss()
                        musicPreview.pause()
                        onOpenExternal(externalUrl)
                    },
                    modifier = Modifier.heightIn(min = 48.dp).testTag("video.player.external"),
                ) {
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                        Icon(Icons.AutoMirrored.Filled.OpenInNew, contentDescription = null)
                        Text(stringResource(R.string.youtube_watch))
                    }
                }
            }
        }
    }
}
