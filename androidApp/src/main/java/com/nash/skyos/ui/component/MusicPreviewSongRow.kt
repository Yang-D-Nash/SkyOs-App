package com.nash.skyos.ui.component

import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.animation.animateContentSize
import androidx.compose.animation.Crossfade
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.res.stringResource
import coil3.compose.AsyncImage
import com.nash.skyos.R
import com.nash.skyos.ui.model.MusicPreviewActivityPresentation
import com.skydown.shared.model.Track

/** Mirrors the compact iOS MusicPreviewTrackRow, without a nested TrackRow card. */
@Composable
fun MusicPreviewSongRow(track: Track, artist: String, requested: Boolean, playing: Boolean,
    failed: Boolean, onActivate: () -> Unit, onOpenOriginal: () -> Unit,
    paused: Boolean = false, animatesLayout: Boolean = true, reservesStatusSpace: Boolean = false) {
    val preview = com.nash.skyos.ui.model.MusicPreviewIdentity.hasPreview(track)
    val external = remember(track.externalUrl) {
        runCatching {
            val url = java.net.URI(track.externalUrl.orEmpty())
            url.scheme.equals("https", true) && !url.host.isNullOrBlank() && url.userInfo == null
        }.getOrDefault(false)
    }
    val largeText = LocalDensity.current.fontScale >= 1.5f
    val interaction = remember(track.trackId) { MutableInteractionSource() }
    val activity = MusicPreviewActivityPresentation.resolve(requested, playing, paused, failed)
    val actionTitle = when {
        !preview -> if (external) stringResource(R.string.music_scene_original) else stringResource(R.string.music_preview_unavailable)
        failed -> stringResource(R.string.music_player_retry_preview)
        paused -> stringResource(R.string.music_player_resume)
        requested -> stringResource(R.string.music_player_pause)
        else -> stringResource(R.string.music_player_play_preview)
    }
    Row(modifier = Modifier.fillMaxWidth()
        .then(if (animatesLayout) Modifier.animateContentSize(
            skydownContentSizeRevealSpec(SkydownMotionTokens.statusEnterDurationMillis)) else Modifier)
        .skydownPressable(interaction, pressedScale = SkydownActionTokens.pressedScale)
        .clickable(interactionSource = interaction, indication = LocalIndication.current,
            enabled = preview || external, role = Role.Button, onClickLabel = actionTitle,
            onClick = if (preview) onActivate else onOpenOriginal)
        .padding(vertical = 8.dp).heightIn(min = SkydownActionTokens.minimumTarget),
        verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
        Box(modifier = Modifier.size(44.dp).clip(RoundedCornerShape(12.dp)), contentAlignment = Alignment.Center) {
            Icon(Icons.Default.MusicNote, contentDescription = null)
            AsyncImage(model = track.artworkUrl100, contentDescription = null,
                contentScale = ContentScale.Crop, modifier = Modifier.fillMaxSize())
        }
        Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(track.trackName, fontSize = 16.2.sp, fontWeight = FontWeight.SemiBold,
                maxLines = if (largeText) Int.MAX_VALUE else 2, overflow = TextOverflow.Ellipsis)
            Text(listOfNotNull(track.artistName?.takeIf { it.isNotBlank() } ?: artist.takeIf { it.isNotBlank() },
                track.collectionName?.takeIf { it.isNotBlank() && !it.equals(track.trackName, true) })
                .joinToString(" · "), fontSize = 12.8.sp,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                maxLines = if (largeText) Int.MAX_VALUE else 1, overflow = TextOverflow.Ellipsis)
            val status = if (!preview) stringResource(R.string.music_preview_unavailable) +
                if (external) " · " + actionTitle else ""
            else when (activity) {
                MusicPreviewActivityPresentation.Failed -> stringResource(R.string.music_player_failed)
                MusicPreviewActivityPresentation.Paused -> stringResource(R.string.music_player_paused)
                MusicPreviewActivityPresentation.Signal -> stringResource(R.string.music_player_playing)
                MusicPreviewActivityPresentation.Pending -> stringResource(R.string.music_player_waiting) + " · " + actionTitle
                MusicPreviewActivityPresentation.Idle -> null
            }
            status?.let {
                Crossfade(targetState = it to failed, animationSpec = skydownCrossfadeSpec(),
                    label = "musicPreviewStatus") { (label, failure) ->
                    Text(label, fontSize = 13.4.sp, color = if (failure) MaterialTheme.colorScheme.error
                        else MaterialTheme.colorScheme.onSurfaceVariant,
                        minLines = if (reservesStatusSpace && !largeText) 2 else 1,
                        maxLines = if (largeText || !reservesStatusSpace) Int.MAX_VALUE else 2, overflow = TextOverflow.Ellipsis)
                }
            }
        }
        if (preview) MusicPreviewActivityIndicator(activity)
        Box(Modifier.size(SkydownActionTokens.minimumTarget), contentAlignment = Alignment.Center) {
            val actionIcon = musicPreviewActionIcon(preview, external, activity)
            Crossfade(targetState = actionIcon, animationSpec = skydownCrossfadeSpec(),
                modifier = Modifier.size(18.dp), label = "musicPreviewAction") { icon ->
                Icon(icon, contentDescription = null, tint = MaterialTheme.colorScheme.primary,
                    modifier = Modifier.fillMaxSize())
            }
        }
    }
}
