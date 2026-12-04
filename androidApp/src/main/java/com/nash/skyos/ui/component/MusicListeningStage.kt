package com.nash.skyos.ui.component

import androidx.compose.animation.Crossfade
import androidx.compose.animation.animateContentSize
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import com.nash.skyos.R
import androidx.compose.ui.unit.dp
import com.nash.skyos.data.ArtistPagesStore
import com.nash.skyos.ui.screen.openExternalLink
import com.nash.skyos.ui.theme.SkydownCinemaEditorialTextStyle
import com.nash.skyos.ui.theme.SkydownListTitleTextStyle
import com.skydown.shared.model.Track

/** Presentation state supplied by the catalog's existing preview player. */
data class MusicStageListeningState(
    val track: Track?,
    val requested: Boolean,
    val playing: Boolean,
    val waiting: Boolean,
    val failed: Boolean,
    val onActivate: () -> Unit,
    val onOpenOriginal: () -> Unit,
    val onStop: () -> Unit,
    val paused: Boolean = false,
)

/** Selected artist and actual catalog song; the catalog retains playback ownership. */
@Composable
fun MusicListeningStage(artist: String, spotifyUrl: String, onOpenArtist: (() -> Unit)?,
    fallbackImageUrl: String = "", listening: MusicStageListeningState? = null) {
    val pages by ArtistPagesStore.pages.collectAsState()
    val page = com.nash.skyos.data.ArtistPageCatalog.resolve(pages, artist)
    val context = LocalContext.current
    val colorScheme = MaterialTheme.colorScheme
    val accessibleType = LocalDensity.current.fontScale >= 1.5f
    val compactVisualDensity = rememberUsesCompactVisualDensity()
    val contentPadding = if (compactVisualDensity) SkydownUiTokens.cardPadding else SkydownCinemaTokens.worldStagePadding.dp
    val image = listOf(page?.heroImageURL, page?.profileImageURL, listening?.track?.artworkUrl100, fallbackImageUrl)
        .firstOrNull { !it.isNullOrBlank() }
    val openArtist: (() -> Unit)? = onOpenArtist
    val hasSpotify = runCatching {
        val uri = java.net.URI(spotifyUrl)
        uri.scheme.equals("https", ignoreCase = true) && !uri.host.isNullOrBlank() && uri.userInfo == null
    }.getOrDefault(false)
    val openSpotify: (() -> Unit)? = if (hasSpotify) {
        { listening?.onStop?.invoke(); openExternalLink(context, spotifyUrl) }
    } else null
    Box(modifier = Modifier.fillMaxWidth().testTag("music.catalog.hero")) {
        // Only the decorative photograph gets a new shot when choosing another artist.
        key(artist) {
            Crossfade(targetState = image, animationSpec = skydownCrossfadeSpec(),
                modifier = Modifier.fillMaxWidth().height((if (accessibleType)
                    SkydownCinemaTokens.worldPhotoAccessibleHeight else SkydownCinemaTokens.worldPhotoHeight).dp)
                    .skydownCinematicArrival(),
                label = "music-focus-artwork") { selectedImage ->
                SkydownWorldPhoto(
                    world = SkydownAtmosphereWorld.Music,
                    backgroundImageUrl = selectedImage,
                    imageRes = R.drawable.skydown_music_detail,
                    artDirection = SkydownPhotoArtDirection.Artist,
                    modifier = Modifier.fillMaxSize(),
                )
            }
        }
        Column(modifier = Modifier.fillMaxWidth().animateContentSize(skydownContentSizeRevealSpec())) {
            // Identity meets the protected photo tail; listening sits in the open room.
            Spacer(Modifier.height(if (accessibleType) 96.dp else 160.dp))
            Column(modifier = Modifier.fillMaxWidth().padding(horizontal = contentPadding).padding(bottom = contentPadding),
                verticalArrangement = Arrangement.spacedBy(SkydownCinemaTokens.worldStageSpacing.dp)) {
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.Top) {
                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano)) {
                        Text(stringResource(if (listening?.track == null) R.string.music_entry_focus
                            else R.string.music_scene_selected_artist), color = colorScheme.onSurfaceVariant,
                            style = MaterialTheme.typography.labelSmall)
                        if (listening?.track != null) {
                            Crossfade(targetState = artist, animationSpec = skydownCrossfadeSpec(),
                                modifier = Modifier.testTag("music.stage.selected_artist"),
                                label = "musicFocusArtist") { name ->
                                Text(name, style = SkydownListTitleTextStyle, color = colorScheme.onSurface,
                                    modifier = if (name == artist) Modifier else Modifier.clearAndSetSemantics {})
                            }
                        }
                    }
                    Icon(Icons.Default.MusicNote, contentDescription = null,
                        tint = colorScheme.onSurfaceVariant, modifier = Modifier.size(18.dp))
                }
                SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Music)
                if (listening?.track == null) Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                    Crossfade(targetState = artist, animationSpec = skydownCrossfadeSpec(),
                        label = "musicFocusHeading") { name ->
                        Text(name, style = SkydownCinemaEditorialTextStyle, color = colorScheme.onSurface,
                            modifier = if (name == artist) Modifier.semantics { heading() }
                            else Modifier.clearAndSetSemantics {})
                    }
                    page?.tagline?.takeIf { it.isNotBlank() }?.let {
                        Text(it, style = MaterialTheme.typography.bodyLarge, color = colorScheme.onSurfaceVariant)
                    }
                }
                listening?.let { state -> state.track?.let { track ->
                    MusicFocusWork(track = track, artist = artist,
                        requested = state.requested, playing = state.playing, failed = state.failed,
                        onActivate = state.onActivate, onOpenOriginal = state.onOpenOriginal, paused = state.paused)
                } }
                MusicStageActions(artist, hasSong = listening?.track != null,
                    onOpenArtist = openArtist, onOpenSpotify = openSpotify)
            }
        }
    }
}
