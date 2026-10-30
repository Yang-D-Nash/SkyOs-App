package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import kotlinx.coroutines.delay
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.material3.TextButton
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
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
    val embedUrl = androidx.compose.runtime.remember(item.url) { resolveYouTubeEmbedUrl(item.url) }
    val externalUrl = remember(item.url) { resolveYouTubeExternalUrl(item.url) }
    var reloadGeneration by remember(item.url) { mutableIntStateOf(0) }
    var loadState by remember(item.url) { mutableStateOf(EmbeddedMediaLoadState.Loading) }
    LaunchedEffect(item.url, reloadGeneration, loadState) {
        if (embedUrl != null && loadState == EmbeddedMediaLoadState.Loading) {
            delay(20_000)
            loadState = EmbeddedMediaLoadState.Slow
        }
    }

    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(usePlatformDefaultWidth = false),
    ) {
        BoxWithConstraints(Modifier.fillMaxWidth().padding(horizontal = SkydownUiTokens.screenHorizontalPadding, vertical = 16.dp)) {
            SkydownCard(
                modifier = Modifier
                    .fillMaxWidth()
                    .heightIn(max = maxHeight)
                    .verticalScroll(rememberScrollState()),
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Column(
                        modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano),
                    ) {
                        Text(
                            text = item.title,
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = androidx.compose.ui.text.font.FontWeight.SemiBold,
                        )
                        if (item.highlight.isNotBlank()) {
                            Text(
                                text = item.highlight,
                                style = MaterialTheme.typography.bodyMedium,
                                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.84f),
                            )
                        }
                        if (item.subtitle.isNotBlank()) {
                            Text(
                                text = item.subtitle,
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                            )
                        }
                    }

                    SkydownPremiumIconAction(
                        icon = Icons.Default.Close,
                        contentDescription = stringResource(R.string.common_close),
                        onClick = onDismiss,
                        accent = MaterialTheme.colorScheme.onSurface,
                        size = 48.dp,
                        iconSize = 19.dp,
                    )
                }

                if (embedUrl != null) {
                    BoxWithConstraints(Modifier.fillMaxWidth().padding(top = 12.dp)) {
                        val playerHeight = (maxWidth * 9f / 16f).coerceAtLeast(200.dp)
                        key(item.url, reloadGeneration) {
                            val attempt = reloadGeneration
                            ExternalVideoWebPlayer(url = embedUrl,
                                modifier = Modifier.fillMaxWidth().height(playerHeight),
                                onLoadState = { if (reloadGeneration == attempt) loadState = it })
                        }
                    }
                    val status = when (loadState) {
                        EmbeddedMediaLoadState.Loading -> R.string.media_embed_loading
                        EmbeddedMediaLoadState.Failed -> R.string.media_embed_failed
                        EmbeddedMediaLoadState.Slow -> R.string.media_embed_slow
                        EmbeddedMediaLoadState.Ready -> null
                    }
                    status?.let { message ->
                        Text(stringResource(message), modifier = Modifier.padding(top = 12.dp)
                            .semantics { liveRegion = LiveRegionMode.Polite },
                            color = if (loadState == EmbeddedMediaLoadState.Failed) MaterialTheme.colorScheme.error
                                else MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                    Text(stringResource(R.string.media_embed_restrictions),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        modifier = Modifier.padding(top = 12.dp))
                    TextButton(onClick = {
                        loadState = EmbeddedMediaLoadState.Loading
                        reloadGeneration++
                    }, modifier = Modifier.heightIn(min = 48.dp)) {
                        Text(stringResource(R.string.media_embed_reload))
                    }
                } else {
                    Text(
                        text = stringResource(R.string.youtube_player_unavailable),
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                        modifier = Modifier.padding(top = 12.dp),
                    )
                }

                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(top = 14.dp),
                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
                ) {
                    if (externalUrl != null) BrandActionButton(
                        text = stringResource(R.string.youtube_watch),
                        onClick = {
                            onDismiss()
                            onOpenExternal(externalUrl)
                        },
                        accent = MaterialTheme.colorScheme.tertiary,
                        modifier = Modifier.fillMaxWidth(),
                    )

                    BrandActionButton(
                        text = stringResource(R.string.common_close),
                        onClick = onDismiss,
                        accent = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.fillMaxWidth(),
                        filled = false,
                    )
                }
            }
        }
    }
}
