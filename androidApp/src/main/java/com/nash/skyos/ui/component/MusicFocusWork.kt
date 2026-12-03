package com.nash.skyos.ui.component

import androidx.compose.foundation.LocalIndication
import androidx.compose.animation.Crossfade
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Pause
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.scale
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.colorspace.ColorSpaces
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownCinemaEditorialTextStyle
import com.nash.skyos.ui.theme.SkydownPrimaryActionTextStyle
import com.nash.skyos.ui.theme.SkydownListTitleTextStyle
import com.nash.skyos.ui.theme.SkydownListMetaTextStyle
import com.nash.skyos.ui.theme.skydownSecondaryBackground
import com.nash.skyos.ui.theme.skydownSecondaryText
import com.nash.skyos.ui.theme.skydownText
import com.skydown.shared.model.Track
import java.net.URI

internal object MusicFocusWorkTokens {
    const val artworkSize = 64f
    const val transportSize = 56f
    const val transportIconSize = 20f
}

/** Work identity and one action; the shared feature session retains playback state. */
@Composable
fun MusicFocusWork(track: Track, artist: String, requested: Boolean, playing: Boolean, failed: Boolean,
    onActivate: (() -> Unit)?, onOpenOriginal: (() -> Unit)?, modifier: Modifier = Modifier,
    paused: Boolean = false, expandedArtwork: Boolean = false) {
    val colors = MaterialTheme.colorScheme
    val hasPreview = com.nash.skyos.ui.model.MusicPreviewIdentity.hasPreview(track)
    val hasOriginal = track.externalUrl?.let { value -> runCatching {
        val url = URI(value)
        url.scheme.equals("https", ignoreCase = true) && !url.host.isNullOrBlank() && url.userInfo == null
    }.getOrDefault(false) } == true
    val canActivate = if (hasPreview) onActivate != null else onOpenOriginal != null && hasOriginal
    val activity = com.nash.skyos.ui.model.MusicPreviewActivityPresentation.resolve(
        requested = requested, playing = playing, paused = paused, failed = failed)
    val actionTitle = when {
        !hasPreview -> stringResource(R.string.music_scene_original)
        failed -> stringResource(R.string.music_player_retry_preview)
        paused -> stringResource(R.string.music_player_resume)
        requested -> stringResource(R.string.music_player_pause)
        else -> stringResource(R.string.music_player_play_preview)
    }
    val status = when {
        !hasPreview -> stringResource(R.string.music_preview_unavailable)
        failed -> stringResource(R.string.music_player_failed)
        paused -> stringResource(R.string.music_player_paused)
        requested && playing -> stringResource(R.string.music_player_playing)
        requested -> stringResource(R.string.music_player_waiting)
        else -> stringResource(R.string.music_scene_preview)
    }
    val surface = colors.primary.compositeOver(colors.skydownSecondaryBackground().copy(alpha = 1f)).convert(ColorSpaces.Srgb)
    val foreground = if (SkydownActionTokens.labelUsesWhite(surface.red, surface.green, surface.blue)) Color.White else Color.Black
    val interaction = remember(track.trackId) { MutableInteractionSource() }
    val reduceMotion = rememberSkydownReduceMotion()
    val artworkScale by animateFloatAsState(
        targetValue = if (!reduceMotion && playing) 1.03f else 1f,
        animationSpec = if (reduceMotion) snap() else tween((MusicWorkFinishTokens.duration * 1000).toInt()),
        label = "musicCoverPlayback",
    )
    Column(modifier.fillMaxWidth().testTag("music.stage.track.${track.trackId}"),
        verticalArrangement = Arrangement.spacedBy(16.dp)) {
        if (expandedArtwork) {
            MusicArtworkThumbnail(url = track.artworkUrl100,
                modifier = Modifier.align(Alignment.CenterHorizontally).size(200.dp)
                    .scale(artworkScale).musicWorkArtworkFinish(colors.skydownText()))
        }
        Text(track.trackName, style = SkydownCinemaEditorialTextStyle,
            color = colors.skydownText(), modifier = Modifier.semantics { heading() }.testTag("music.stage.work.title"))
        Row(horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.CenterVertically) {
            if (!expandedArtwork) {
                MusicArtworkThumbnail(url = track.artworkUrl100,
                    modifier = Modifier.size(MusicFocusWorkTokens.artworkSize.dp)
                        .scale(artworkScale).musicWorkArtworkFinish(colors.skydownText()))
            }
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text(track.artistName?.trim()?.takeIf { it.isNotEmpty() } ?: artist,
                    style = SkydownListTitleTextStyle, color = colors.skydownText())
                track.collectionName?.trim()?.takeIf { it.isNotEmpty() && !it.equals(track.trackName, ignoreCase = true) }?.let {
                    Text(it, style = SkydownListMetaTextStyle, color = colors.skydownSecondaryText())
                }
            }
        }
        Row(Modifier.fillMaxWidth().alpha(if (canActivate) 1f else 0.6f)
            .skydownPressable(interaction, enabled = canActivate, pressedAlpha = 1f)
            .clickable(interactionSource = interaction, indication = LocalIndication.current,
                enabled = canActivate, role = Role.Button, onClickLabel = actionTitle,
                onClick = { if (canActivate) { if (hasPreview) onActivate?.invoke() else onOpenOriginal?.invoke() } })
            .semantics(mergeDescendants = true) {
                role = Role.Button
                contentDescription = "$actionTitle, ${track.trackName}"
                stateDescription = status
            }.testTag("music.stage.transport"),
            horizontalArrangement = Arrangement.spacedBy(16.dp), verticalAlignment = Alignment.CenterVertically) {
            Box(Modifier.size(MusicFocusWorkTokens.transportSize.dp)
                .musicWorkTransportFinish(if (canActivate) foreground else colors.skydownSecondaryText(),
                    active = hasPreview && canActivate && requested && !paused && !failed, enabled = canActivate)
                .background(if (canActivate) surface else colors.skydownSecondaryBackground(), CircleShape), contentAlignment = Alignment.Center) {
                Icon(when {
                    !hasPreview -> Icons.AutoMirrored.Filled.OpenInNew
                    failed -> Icons.Default.Refresh
                    requested && !paused -> Icons.Default.Pause
                    else -> Icons.Default.PlayArrow
                }, contentDescription = null, tint = if (canActivate) foreground else colors.skydownSecondaryText(),
                    modifier = Modifier.size(MusicFocusWorkTokens.transportIconSize.dp))
            }
            Column(Modifier.weight(1f).clearAndSetSemantics {}, verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Crossfade(targetState = actionTitle to status, label = "musicWorkLabels",
                    animationSpec = if (reduceMotion) snap() else tween((MusicWorkFinishTokens.duration * 1000).toInt())) { labels ->
                    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(labels.first, style = SkydownPrimaryActionTextStyle, color = colors.skydownText())
                        Text(labels.second, style = SkydownBodyCaptionTextStyle,
                            color = if (failed) colors.error else colors.skydownSecondaryText())
                    }
                }
            }
            if (hasPreview) MusicPreviewActivityIndicator(activity)
        }
    }
}
