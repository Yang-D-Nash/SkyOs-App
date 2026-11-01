package com.nash.skyos.ui.component

import androidx.compose.foundation.LocalIndication
import androidx.compose.animation.Crossfade
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Pause
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.colorspace.ColorSpaces
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.layout.ContentScale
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
import androidx.compose.ui.unit.sp
import coil3.compose.AsyncImage
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle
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
    paused: Boolean = false) {
    val colors = MaterialTheme.colorScheme
    val hasPreview = com.nash.skyos.ui.model.MusicPreviewIdentity.hasPreview(track)
    val hasOriginal = track.externalUrl?.let { value -> runCatching {
        val url = URI(value)
        url.scheme.equals("https", ignoreCase = true) && !url.host.isNullOrBlank() && url.userInfo == null
    }.getOrDefault(false) } == true
    val canActivate = if (hasPreview) onActivate != null else onOpenOriginal != null && hasOriginal
    val waiting = hasPreview && requested && !playing && !paused && !failed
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
    Column(modifier.fillMaxWidth().testTag("music.stage.track.${track.trackId}"),
        verticalArrangement = Arrangement.spacedBy(16.dp)) {
        Text(track.trackName, style = SkydownSectionTitleTextStyle.copy(fontSize = SkydownCinemaTokens.editorialTitleSize.sp, lineHeight = 42.sp),
            color = colors.skydownText(), modifier = Modifier.semantics { heading() }.testTag("music.stage.work.title"))
        Row(horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.CenterVertically) {
            Box(Modifier.size(MusicFocusWorkTokens.artworkSize.dp).musicWorkArtworkFinish(colors.skydownText())
                .clip(RoundedCornerShape(SkydownUiTokens.compactRadius)), contentAlignment = Alignment.Center) {
                Icon(Icons.Default.MusicNote, contentDescription = null, tint = colors.skydownSecondaryText())
                AsyncImage(model = track.artworkUrl100, contentDescription = null,
                    contentScale = ContentScale.Crop, modifier = Modifier.fillMaxSize())
            }
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text(track.artistName?.trim()?.takeIf { it.isNotEmpty() } ?: artist,
                    style = MaterialTheme.typography.titleMedium, color = colors.skydownText())
                track.collectionName?.trim()?.takeIf { it.isNotEmpty() && !it.equals(track.trackName, ignoreCase = true) }?.let {
                    Text(it, style = MaterialTheme.typography.bodySmall, color = colors.skydownSecondaryText())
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
                if (waiting) SkydownPremiumCircularProgress(Modifier.size(24.dp).clearAndSetSemantics {}, accent = foreground, strokeWidth = 2.dp)
                Icon(when {
                    !hasPreview -> Icons.AutoMirrored.Filled.OpenInNew
                    failed -> Icons.Default.Refresh
                    requested && !paused -> Icons.Default.Pause
                    else -> Icons.Default.PlayArrow
                }, contentDescription = null, tint = if (canActivate) foreground else colors.skydownSecondaryText(),
                    modifier = Modifier.size(if (waiting) 8.dp else MusicFocusWorkTokens.transportIconSize.dp))
            }
            Column(Modifier.weight(1f).clearAndSetSemantics {}, verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Crossfade(targetState = actionTitle to status, label = "musicWorkLabels",
                    animationSpec = if (reduceMotion) snap() else tween((MusicWorkFinishTokens.duration * 1000).toInt())) { labels ->
                    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(labels.first, style = MaterialTheme.typography.titleMedium, color = colors.skydownText())
                        Text(labels.second, style = SkydownBodyCaptionTextStyle,
                            color = if (failed) colors.error else colors.skydownSecondaryText())
                    }
                }
            }
        }
    }
}
