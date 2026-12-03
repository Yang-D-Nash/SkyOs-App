package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Fullscreen
import androidx.compose.material.icons.filled.FullscreenExit
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.R
import com.nash.skyos.ui.model.MusicPreviewPhase
import com.nash.skyos.ui.model.MusicPreviewSession
import com.skydown.shared.model.Track

/** Expanding or collapsing changes the presentation while the session retains playback. */
@Composable
internal fun MusicPlayerHero(
    preview: MusicPreviewSession,
    track: Track,
    artist: String,
    onActivate: () -> Unit,
    onOpenOriginal: () -> Unit,
    entry: @Composable () -> Unit,
) {
    val registry = remember(track.trackId) { SkydownHeroRegistry() }
    var expanded by remember(track.trackId, artist) { mutableStateOf(false) }
    Row(
        Modifier.fillMaxWidth().skydownHeroSource(SkydownHeroSourceId.musicPlayer, registry),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(Modifier.weight(1f)) { entry() }
        SkydownPremiumIconAction(
            icon = Icons.Default.Fullscreen,
            contentDescription = stringResource(R.string.music_player_expand),
            size = SkydownActionTokens.minimumTarget,
            accent = MaterialTheme.colorScheme.primary,
            modifier = Modifier.testTag("music.player.expand"),
            onClick = { expanded = true },
        )
    }

    if (expanded) {
        val hero = rememberSkydownHeroStageState(SkydownHeroSourceId.musicPlayer, registry) { expanded = false }
        val playback by preview.state.collectAsStateWithLifecycle()
        val selected = playback.isTrack(track)
        Dialog(
            onDismissRequest = hero::close,
            properties = DialogProperties(usePlatformDefaultWidth = false),
        ) {
            SkydownHeroStage(hero) {
                Box(
                    Modifier.fillMaxSize().background(MaterialTheme.colorScheme.background).safeDrawingPadding(),
                    contentAlignment = Alignment.TopCenter,
                ) {
                    Column(
                        Modifier.widthIn(max = 560.dp).fillMaxWidth().verticalScroll(rememberScrollState()).padding(20.dp),
                        verticalArrangement = Arrangement.spacedBy(24.dp),
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Text(stringResource(R.string.music_scene_preview), Modifier.weight(1f),
                                style = MaterialTheme.typography.labelSmall)
                            SkydownPremiumIconAction(
                                icon = Icons.Default.FullscreenExit,
                                contentDescription = stringResource(R.string.music_player_collapse),
                                size = SkydownActionTokens.minimumTarget,
                                accent = MaterialTheme.colorScheme.primary,
                                onClick = hero::close,
                            )
                        }
                        MusicFocusWork(
                            track = track, artist = artist,
                            requested = selected && playback.active,
                            playing = selected && playback.phase == MusicPreviewPhase.Playing,
                            failed = selected && playback.phase == MusicPreviewPhase.Failed,
                            paused = selected && playback.phase == MusicPreviewPhase.Paused,
                            onActivate = onActivate, onOpenOriginal = onOpenOriginal, expandedArtwork = true,
                        )
                    }
                }
            }
        }
    }
}
