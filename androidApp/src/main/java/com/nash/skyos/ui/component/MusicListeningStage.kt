package com.nash.skyos.ui.component

import androidx.compose.foundation.background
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
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.res.painterResource
import androidx.compose.foundation.Image
import com.nash.skyos.R
import androidx.compose.ui.unit.dp
import coil3.compose.AsyncImage
import androidx.compose.animation.Crossfade
import androidx.compose.animation.animateContentSize
import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPagesStore
import com.nash.skyos.ui.model.musicArtistKey
import com.nash.skyos.ui.screen.openExternalLink
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle
import com.nash.skyos.ui.theme.skydownAccentMystic

/** Selected artist focus, matching iOS artwork height and explicit destination actions. */
@Composable
fun MusicListeningStage(artist: String, spotifyUrl: String, onOpenArtist: (() -> Unit)?, fallbackImageUrl: String = "") {
    val pages by ArtistPagesStore.pages.collectAsState()
    val page = pages.filter { it.brand == ArtistPageBrand.Zweizwei &&
        musicArtistKey(it.artistName) == musicArtistKey(artist) }.maxByOrNull { it.updatedAtEpochMillis }
    val context = LocalContext.current
    Surface(shape = RoundedCornerShape(24.dp), modifier = Modifier.fillMaxWidth()) {
        Column {
            Box(modifier = Modifier.fillMaxWidth().heightIn(min = if (LocalDensity.current.fontScale >= 1.5f) 240.dp else 180.dp).background(Color(0xFF0E1114))) {
                val image = listOf(page?.heroImageURL, page?.profileImageURL, fallbackImageUrl).firstOrNull { !it.isNullOrBlank() }
                Crossfade(targetState = image, animationSpec = skydownCrossfadeSpec(),
                    modifier = Modifier.matchParentSize(), label = "music-focus-artwork") { selectedImage ->
                    Box(Modifier.fillMaxSize()) {
                        Image(painterResource(R.drawable.skydown_music_detail), contentDescription = null,
                            contentScale = ContentScale.Crop, modifier = Modifier.matchParentSize())
                        if (!selectedImage.isNullOrBlank()) AsyncImage(model = selectedImage, contentDescription = null,
                            contentScale = ContentScale.Crop, alignment = Alignment.TopCenter,
                            modifier = Modifier.matchParentSize())
                    }
                }
                SkydownCinemaScrim(MaterialTheme.colorScheme.skydownAccentMystic(), Modifier.matchParentSize())
                Column(modifier = Modifier.fillMaxWidth().animateContentSize(skydownContentSizeRevealSpec()).padding(16.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
                    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                        Text(stringResource(R.string.music_entry_focus), modifier = Modifier.weight(1f),
                            color = Color.White.copy(alpha = .8f), style = MaterialTheme.typography.labelSmall)
                        Icon(Icons.Default.MusicNote, contentDescription = null,
                            tint = Color.White.copy(alpha = .8f), modifier = Modifier.size(18.dp))
                    }
                    Spacer(Modifier.height((if (LocalDensity.current.fontScale >= 1.5f)
                        SkydownCinemaTokens.accessibleBreathingRoom else SkydownCinemaTokens.imageBreathingRoom).dp))
                    Text(artist, style = SkydownSectionTitleTextStyle, color = Color.White)
                    page?.tagline?.takeIf { it.isNotBlank() }?.let { Text(it, color = Color.White.copy(alpha = .9f)) }
                }
            }
            if (LocalDensity.current.fontScale < 1.5f) Row(
                modifier = Modifier.fillMaxWidth().padding(16.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                if (onOpenArtist != null) BrandActionButton(stringResource(R.string.music_entry_artist), onOpenArtist,
                    MaterialTheme.colorScheme.primary, modifier = Modifier.weight(1f))
                BrandActionButton("In Spotify", { openExternalLink(context, spotifyUrl) }, MaterialTheme.colorScheme.primary,
                    modifier = Modifier.weight(1f), filled = false)
            } else Column(modifier = Modifier.fillMaxWidth().padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                if (onOpenArtist != null) BrandActionButton(stringResource(R.string.music_entry_artist), onOpenArtist,
                    MaterialTheme.colorScheme.primary, modifier = Modifier.fillMaxWidth())
                BrandActionButton("In Spotify", { openExternalLink(context, spotifyUrl) }, MaterialTheme.colorScheme.primary,
                    modifier = Modifier.fillMaxWidth(), filled = false)
            }
        }
    }
}
