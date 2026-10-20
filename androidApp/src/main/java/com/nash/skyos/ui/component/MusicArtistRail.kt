package com.nash.skyos.ui.component

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import coil3.compose.AsyncImage
import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPagesStore
import com.nash.skyos.ui.model.musicArtistKey

/** iOS MusicArtistSelector dimensions and selection semantics. */
@Composable
fun MusicArtistRail(artists: List<String>, selectedArtist: String, onSelect: (String) -> Unit) {
    val pages by ArtistPagesStore.pages.collectAsState()
    LazyRow(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        items(artists, key = { it }) { artist ->
            val chosen = artist == selectedArtist
            val page = pages.filter { it.brand == ArtistPageBrand.Zweizwei &&
                musicArtistKey(it.artistName) == musicArtistKey(artist) }.maxByOrNull { it.updatedAtEpochMillis }
            Surface(onClick = { if (!chosen) onSelect(artist) },
                shape = RoundedCornerShape(SkydownUiTokens.cardCornerRadius),
                color = if (chosen) MaterialTheme.colorScheme.primary.copy(alpha = .10f)
                    else androidx.compose.ui.graphics.Color.Transparent,
                border = BorderStroke(1.5.dp, MaterialTheme.colorScheme.primary.copy(alpha = if (chosen) .55f else 0f)),
                modifier = Modifier.semantics { selected = chosen }) {
                Column(modifier = Modifier.padding(10.dp).width(132.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Box(modifier = Modifier.size(112.dp).clip(RoundedCornerShape(14.dp)), contentAlignment = Alignment.Center) {
                        Icon(Icons.Default.MusicNote, contentDescription = null)
                        val image = page?.profileImageURL?.takeIf { it.isNotBlank() } ?: page?.heroImageURL
                        if (!image.isNullOrBlank()) AsyncImage(model = image, contentDescription = null,
                            modifier = Modifier.fillMaxSize(), contentScale = ContentScale.Crop)
                    }
                    Text(artist, style = MaterialTheme.typography.titleMedium)
                }
            }
        }
    }
}
