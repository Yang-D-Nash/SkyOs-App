package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import coil3.compose.AsyncImage
import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPagesStore
import com.nash.skyos.ui.model.musicArtistKey
import com.nash.skyos.ui.screen.openExternalLink
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle

/** Selected artist focus, matching iOS artwork height and explicit destination actions. */
@Composable
fun MusicListeningStage(artist: String, spotifyUrl: String, onOpenArtist: (() -> Unit)?) {
    val pages by ArtistPagesStore.pages.collectAsState()
    val page = pages.filter { it.brand == ArtistPageBrand.Zweizwei &&
        musicArtistKey(it.artistName) == musicArtistKey(artist) }.maxByOrNull { it.updatedAtEpochMillis }
    val context = LocalContext.current
    Surface(shape = RoundedCornerShape(24.dp), modifier = Modifier.fillMaxWidth()) {
        Column {
            Box(modifier = Modifier.fillMaxWidth().heightIn(min = 180.dp).background(Color(0xFF0E1114))) {
                val image = page?.heroImageURL?.takeIf { it.isNotBlank() } ?: page?.profileImageURL
                if (!image.isNullOrBlank()) AsyncImage(model = image, contentDescription = null,
                    contentScale = ContentScale.Crop, modifier = Modifier.matchParentSize())
                Box(modifier = Modifier.matchParentSize().background(Brush.verticalGradient(
                    listOf(Color.Black.copy(alpha = .2f), Color.Black.copy(alpha = .58f), Color.Black.copy(alpha = .94f)))))
                Column(modifier = Modifier.fillMaxWidth().padding(16.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
                    Text("IM FOKUS", color = Color.White.copy(alpha = .8f), style = MaterialTheme.typography.labelSmall)
                    Spacer(Modifier.height(32.dp))
                    Text(artist, style = SkydownSectionTitleTextStyle, color = Color.White)
                    page?.tagline?.takeIf { it.isNotBlank() }?.let { Text(it, color = Color.White.copy(alpha = .9f)) }
                }
            }
            Column(modifier = Modifier.fillMaxWidth().padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                if (onOpenArtist != null) Button(onClick = onOpenArtist, modifier = Modifier.fillMaxWidth()) { Text("Artist entdecken") }
                OutlinedButton(onClick = { openExternalLink(context, spotifyUrl) }, modifier = Modifier.fillMaxWidth()) { Text("In Spotify") }
            }
        }
    }
}
