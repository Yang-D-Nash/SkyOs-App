package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.width
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.Alignment
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.ui.model.MusicPreviewPhase
import com.nash.skyos.ui.screen.openExternalLink

/** The currently playing work stays controllable while browsing a different artist. Never relabel it. */
@Composable
fun ActiveMusicPreviewTransport(modifier: Modifier = Modifier) {
    val preview = rememberMusicPreviewSession()
    val state by preview.state.collectAsStateWithLifecycle()
    val track = state.track ?: return
    val context = LocalContext.current
    Column(modifier.fillMaxWidth().testTag("music.session.active"),
        verticalArrangement = Arrangement.spacedBy(8.dp)) {
        HorizontalDivider(color = MaterialTheme.colorScheme.primary.copy(alpha = 0.24f))
        Text(stringResource(R.string.music_scene_preview), style = MaterialTheme.typography.labelSmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant)
        Row(verticalAlignment = Alignment.CenterVertically) {
        Column(Modifier.weight(1f)) {
            MusicPlayerHero(preview, track, state.artistScope.orEmpty(),
                onActivate = { preview.toggle(track, state.artistScope) },
                onOpenOriginal = { preview.pause(); track.externalUrl?.let { openExternalLink(context, it) } },
            ) {
                MusicPreviewSongRow(track = track, artist = state.artistScope.orEmpty(),
                    requested = state.active, playing = state.phase == MusicPreviewPhase.Playing,
                    failed = state.phase == MusicPreviewPhase.Failed,
                    paused = state.phase == MusicPreviewPhase.Paused, animatesLayout = false, reservesStatusSpace = true,
                    onActivate = { preview.toggle(track, state.artistScope) },
                    onOpenOriginal = { preview.pause(); track.externalUrl?.let { openExternalLink(context, it) } })
            }
        }
        Spacer(Modifier.width(12.dp))
        SkydownPremiumIconAction(icon = Icons.Default.Close,
            contentDescription = stringResource(R.string.music_player_close),
            size = SkydownActionTokens.minimumTarget,
            accent = MaterialTheme.colorScheme.onSurfaceVariant,
            modifier = Modifier.testTag("music.active.preview.clear"), onClick = { preview.clear() })
        }
    }
}
