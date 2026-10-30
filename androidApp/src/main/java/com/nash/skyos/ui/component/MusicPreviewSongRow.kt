package com.nash.skyos.ui.component

import androidx.compose.foundation.clickable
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
import androidx.compose.material.icons.filled.OpenInNew
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.Stop
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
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
import coil3.compose.AsyncImage
import com.skydown.shared.model.Track

/** Mirrors the compact iOS MusicPreviewTrackRow, without a nested TrackRow card. */
@Composable
fun MusicPreviewSongRow(track: Track, artist: String, requested: Boolean, playing: Boolean,
    waiting: Boolean, failed: Boolean, onActivate: () -> Unit, onOpenOriginal: () -> Unit) {
    val preview = track.previewUrl?.startsWith("https://") == true
    val external = !track.externalUrl.isNullOrBlank()
    val largeText = LocalDensity.current.fontScale >= 1.5f
    val actionTitle = when {
        !preview -> if (external) "Spotify öffnen" else "Keine Hörprobe verfügbar"
        failed -> "Hörprobe erneut versuchen"
        requested -> "Hörprobe stoppen"
        else -> "Hörprobe abspielen"
    }
    Row(modifier = Modifier.fillMaxWidth()
        .clickable(enabled = preview || external, role = Role.Button, onClickLabel = actionTitle,
            onClick = if (preview) onActivate else onOpenOriginal)
        .padding(vertical = 8.dp).heightIn(min = 44.dp),
        verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
        Box(modifier = Modifier.size(44.dp).clip(RoundedCornerShape(12.dp)), contentAlignment = Alignment.Center) {
            Icon(Icons.Default.MusicNote, contentDescription = null)
            AsyncImage(model = track.artworkUrl100, contentDescription = null,
                contentScale = ContentScale.Crop, modifier = Modifier.fillMaxSize())
        }
        Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(track.trackName, fontSize = 16.2.sp, fontWeight = FontWeight.SemiBold,
                maxLines = if (largeText) Int.MAX_VALUE else 2, overflow = TextOverflow.Ellipsis)
            Text(track.collectionName ?: artist, fontSize = 12.8.sp,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                maxLines = if (largeText) Int.MAX_VALUE else 1, overflow = TextOverflow.Ellipsis)
            val status = when {
                failed -> "Hörprobe nicht verfügbar · Erneut versuchen"
                !preview -> if (external) "Keine Hörprobe verfügbar · Spotify öffnen" else "Keine Hörprobe verfügbar"
                waiting -> "Hörprobe wird geladen …"
                requested && playing -> "Hörprobe läuft"
                else -> null
            }
            status?.let { Text(it, fontSize = 13.4.sp, color = if (failed) MaterialTheme.colorScheme.error
                else MaterialTheme.colorScheme.onSurfaceVariant) }
        }
        if (requested && waiting && !failed) CircularProgressIndicator(modifier = Modifier.size(18.dp), strokeWidth = 2.dp)
        else Icon(when {
            failed -> Icons.Default.Refresh
            !preview -> if (external) Icons.Default.OpenInNew else Icons.Default.MusicNote
            requested -> Icons.Default.Stop
            else -> Icons.Default.PlayArrow
        }, contentDescription = null,
            tint = MaterialTheme.colorScheme.primary, modifier = Modifier.size(18.dp))
    }
}
