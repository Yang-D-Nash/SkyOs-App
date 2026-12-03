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
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import kotlinx.coroutines.delay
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
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.resolveYouTubeVideoId
import kotlinx.coroutines.launch

@Composable
fun YouTubePlayerDialog(
    item: VideoYouTubeItem,
    onDismiss: () -> Unit,
    heroId: String? = null,
    heroRegistry: SkydownHeroRegistry? = null,
    onOpenExternal: (String) -> Unit,
    originArtist: String = "",
) {
    val musicPreview = rememberMusicPreviewSession()
    val accountEpoch by AppSessionStore.sessionGeneration.collectAsState()
    val origin = originArtist.trim()
    LaunchedEffect(item.id, item.url) { musicPreview.pause() }
    val embedUrl = androidx.compose.runtime.remember(item.url) { resolveYouTubeEmbedUrl(item.url) }
    val externalUrl = remember(item.url) { resolveYouTubeExternalUrl(item.url) }
    val playerIdentity = Triple(item.id, item.url, accountEpoch)
    val currentPlayerIdentity by rememberUpdatedState(playerIdentity)
    var reloadGeneration by remember(playerIdentity) { mutableIntStateOf(0) }
    var loadState by remember(playerIdentity) { mutableStateOf(EmbeddedMediaLoadState.Loading) }
    var moreMenu by remember(playerIdentity, reloadGeneration) { mutableStateOf(false) }
    val capture = remember(playerIdentity, reloadGeneration) { YouTubeResumeActions() }
    val scope = rememberCoroutineScope()
    var actionPending by remember(playerIdentity) { mutableStateOf(false) }
    fun afterCapture(action: () -> Unit) {
        if (actionPending || playerIdentity.third != AppSessionStore.sessionGeneration.value) return
        val expectedEpoch = AppSessionStore.sessionGeneration.value
        val attempt = reloadGeneration
        actionPending = true
        scope.launch {
            try {
                capture.captureAndPause()
                if (currentPlayerIdentity == playerIdentity && attempt == reloadGeneration &&
                    expectedEpoch == AppSessionStore.sessionGeneration.value) action()
            } finally { actionPending = false }
        }
    }
    fun reloadPlayer() {
        if (embedUrl == null) return
        afterCapture {
            moreMenu = false
            loadState = EmbeddedMediaLoadState.Loading
            reloadGeneration++
        }
    }
    val heroStage = rememberSkydownHeroStageState(heroId, heroRegistry, onClosed = onDismiss)
    // Erst Position sichern, dann zur Quelle zurück animieren; danach schließt der Dialog.
    val closeWithHero: () -> Unit = { afterCapture(heroStage::close) }
    LaunchedEffect(playerIdentity, reloadGeneration, loadState) {
        if (embedUrl != null && loadState == EmbeddedMediaLoadState.Loading) {
            delay(20_000)
            if (currentPlayerIdentity == playerIdentity && playerIdentity.third == AppSessionStore.sessionGeneration.value &&
                loadState == EmbeddedMediaLoadState.Loading) loadState = EmbeddedMediaLoadState.Slow
        }
    }

    Dialog(
        onDismissRequest = closeWithHero,
        properties = DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false),
    ) {
        SkydownHeroStage(heroStage) {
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
                    if (origin.isNotEmpty()) SkydownPremiumIconAction(
                        icon = Icons.AutoMirrored.Filled.ArrowBack,
                        contentDescription = stringResource(R.string.video_player_back_to_artist, origin),
                        onClick = closeWithHero, accent = MaterialTheme.colorScheme.onSurface, enabled = !actionPending,
                        modifier = Modifier.testTag("video.player.close"), size = 48.dp, iconSize = 19.dp)
                    Text(origin.ifEmpty { stringResource(R.string.video_topbar_title) }, modifier = Modifier.weight(1f),
                        style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.onSurface)

                    if (embedUrl != null) Box {
                        SkydownPremiumIconAction(
                            icon = Icons.Default.MoreVert,
                            contentDescription = stringResource(R.string.video_player_more),
                            onClick = { moreMenu = true },
                            enabled = !actionPending,
                            accent = MaterialTheme.colorScheme.onSurface,
                            modifier = Modifier.testTag("video.player.more"),
                            size = 48.dp,
                            iconSize = 19.dp,
                        )
                        DropdownMenu(expanded = moreMenu, onDismissRequest = { moreMenu = false }) {
                            DropdownMenuItem(
                                text = { Text(stringResource(R.string.media_embed_reload)) },
                                onClick = ::reloadPlayer, enabled = !actionPending,
                                modifier = Modifier.testTag("video.player.menu.reload"),
                            )
                        }
                    }
                    if (origin.isEmpty()) SkydownPremiumIconAction(
                        icon = Icons.Default.Close,
                        contentDescription = stringResource(R.string.common_close),
                        onClick = closeWithHero,
                        enabled = !actionPending,
                        accent = MaterialTheme.colorScheme.onSurface,
                        modifier = Modifier.testTag("video.player.close"),
                        size = 48.dp,
                        iconSize = 19.dp,
                    )
                }

                Column(Modifier.fillMaxWidth().weight(1f).verticalScroll(rememberScrollState())
                    .padding(bottom = SkydownUiTokens.cardPadding),
                    verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    if (embedUrl != null) {
                        BoxWithConstraints(Modifier.fillMaxWidth()) {
                            val playerHeight = (maxWidth * 9f / 16f).coerceAtLeast(200.dp)
                            key(playerIdentity, reloadGeneration) {
                                val requestedIdentity = playerIdentity
                                val attempt = reloadGeneration
                                YouTubeWebPlayer(videoID = checkNotNull(resolveYouTubeVideoId(item.url)), fallbackUrl = embedUrl,
                                    actions = capture,
                                    modifier = Modifier.fillMaxWidth().height(playerHeight),
                                    onLoadState = {
                                        if (requestedIdentity == currentPlayerIdentity && reloadGeneration == attempt &&
                                            requestedIdentity.third == AppSessionStore.sessionGeneration.value) loadState = it
                                    })
                            }
                        }
                    } else {
                        YouTubePlayerInvalidSource()
                    }

                    VideoSceneHeading(item.title, item.subtitle)
                    if (embedUrl != null) YouTubePlayerLoadStatus(loadState, !actionPending, ::reloadPlayer)
                    if (item.highlight.isNotBlank() && item.highlight != item.subtitle && item.highlight != item.title)
                        Text(item.highlight, style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)

                    if (externalUrl != null) TextButton(
                        onClick = { afterCapture {
                            onDismiss()
                            musicPreview.pause()
                            onOpenExternal(externalUrl)
                        } }, enabled = !actionPending,
                        modifier = Modifier.fillMaxWidth().heightIn(min = SkydownActionTokens.minimumTarget).testTag("video.player.external"),
                        contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = SkydownActionTokens.horizontalPadding),
                    ) {
                        Text(stringResource(R.string.youtube_watch), modifier = Modifier.weight(1f),
                            style = com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
                        Icon(Icons.AutoMirrored.Filled.OpenInNew, contentDescription = null,
                            modifier = Modifier.size(SkydownActionTokens.indicatorSize), tint = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                }
            }
        }
    }
}
