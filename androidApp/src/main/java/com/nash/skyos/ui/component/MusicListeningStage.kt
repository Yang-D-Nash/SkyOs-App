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
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import com.nash.skyos.R
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.data.ArtistPagesStore
import com.nash.skyos.ui.screen.openExternalLink
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle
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
    val openSpotify: () -> Unit = { listening?.onStop?.invoke(); openExternalLink(context, spotifyUrl) }
    Box(modifier = Modifier.fillMaxWidth().testTag("music.catalog.hero")) {
        Crossfade(targetState = image, animationSpec = skydownCrossfadeSpec(),
            modifier = Modifier.fillMaxWidth().height((if (accessibleType)
                SkydownCinemaTokens.worldPhotoAccessibleHeight else SkydownCinemaTokens.worldPhotoHeight).dp),
            label = "music-focus-artwork") { selectedImage ->
            SkydownWorldPhoto(
                world = SkydownAtmosphereWorld.Music,
                backgroundImageUrl = selectedImage,
                imageRes = R.drawable.skydown_music_detail,
                artDirection = SkydownPhotoArtDirection.Artist,
                modifier = Modifier.fillMaxSize(),
            )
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
                        if (listening?.track != null) Text(artist, style = MaterialTheme.typography.titleMedium,
                            color = colorScheme.onSurface, modifier = Modifier.testTag("music.stage.selected_artist"))
                    }
                    Icon(Icons.Default.MusicNote, contentDescription = null,
                        tint = colorScheme.onSurfaceVariant, modifier = Modifier.size(18.dp))
                }
                if (listening?.track == null) Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                    Text(artist, style = SkydownSectionTitleTextStyle.copy(
                        fontSize = SkydownCinemaTokens.editorialTitleSize.sp, lineHeight = 44.sp),
                        color = colorScheme.onSurface, modifier = Modifier.semantics { heading() })
                    page?.tagline?.takeIf { it.isNotBlank() }?.let {
                        Text(it, style = MaterialTheme.typography.bodyLarge, color = colorScheme.onSurfaceVariant)
                    }
                }
                listening?.let { state -> state.track?.let { track ->
                    MusicFocusWork(track = track, artist = artist,
                        requested = state.requested, playing = state.playing, failed = state.failed,
                        onActivate = state.onActivate, onOpenOriginal = state.onOpenOriginal, paused = state.paused)
                } }
                if (!accessibleType) Row(
                    modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    if (openArtist != null) BrandActionButton(stringResource(R.string.music_entry_artist), openArtist,
                        colorScheme.primary, modifier = Modifier.weight(1f).testTag("music.artist.open_page.$artist"),
                        icon = Icons.AutoMirrored.Filled.ArrowForward, maxLines = Int.MAX_VALUE, filled = listening?.track == null)
                    MusicSpotifyAction(openSpotify, Modifier.weight(1f).testTag("music.artist.open_spotify.$artist"))
                } else Column(modifier = Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    if (openArtist != null) BrandActionButton(stringResource(R.string.music_entry_artist), openArtist,
                        colorScheme.primary, modifier = Modifier.fillMaxWidth().testTag("music.artist.open_page.$artist"),
                        icon = Icons.AutoMirrored.Filled.ArrowForward, maxLines = Int.MAX_VALUE, filled = listening?.track == null)
                    MusicSpotifyAction(openSpotify, Modifier.fillMaxWidth().testTag("music.artist.open_spotify.$artist"))
                }
            }
        }
    }
}

/** Provider handoff is secondary to the real in-app preview, with an explicit external-link icon. */
@Composable
private fun MusicSpotifyAction(onClick: () -> Unit, modifier: Modifier) {
    TextButton(onClick = onClick, modifier = modifier.heightIn(min = 48.dp)) {
        Text(stringResource(R.string.music_journey_spotify), modifier = Modifier.weight(1f),
            style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        Icon(Icons.AutoMirrored.Filled.OpenInNew, contentDescription = null,
            modifier = Modifier.padding(start = 6.dp).size(16.dp), tint = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}
