package com.nash.skyos.ui.component

import androidx.compose.animation.Crossfade
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.platform.LocalUriHandler
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownFonts

private const val SITE = "https://www.skydown.de/"
private data class EditorialFilm(val title: String, val slug: String, val still: Int)
private val films = listOf(
    EditorialFilm("Zweifel", "zweifel", R.drawable.editorial_zweifel),
    EditorialFilm("Inlitore", "in-litore", R.drawable.editorial_inlitore),
    EditorialFilm("Crumble", "crumble", R.drawable.editorial_crumble),
    EditorialFilm("Realtalk", "realtalk", R.drawable.editorial_realtalk),
)

@Composable
internal fun HomePublicStudioLinks(
    development: Boolean,
    reduceMotion: Boolean,
    selectedFilmSlug: String,
    onSelectFilm: (String) -> Unit,
) {
    val uri = LocalUriHandler.current
    val entries = if (development) listOf(
        R.string.home_public_profile to "profil",
        R.string.home_public_development to "standard#app",
        R.string.home_public_channels to "links",
    ) else listOf(
        R.string.home_public_backstage to "#einblicke",
        R.string.home_public_grading to "#color",
        R.string.home_public_standard to "standard",
    )
    Column(Modifier.testTag(if (development) "home.services.public_profile" else "home.services.public_standard")) {
        if (!development) EditorialFilmStrip(reduceMotion, selectedFilmSlug, onSelectFilm) {
            uri.openUri(SITE + "filme/" + it)
        }
        entries.forEach { (name, path) ->
            TextButton(onClick = { uri.openUri(SITE + path) }, modifier = Modifier.heightIn(min = 48.dp)) {
                Text(stringResource(name), Modifier.weight(1f, fill = false))
                Icon(Icons.AutoMirrored.Filled.OpenInNew, contentDescription = null)
            }
        }
    }
}

@Composable
private fun EditorialFilmStrip(
    reduceMotion: Boolean,
    selectedFilmSlug: String,
    onSelectFilm: (String) -> Unit,
    onOpenFilm: (String) -> Unit,
) {
    val selectedIndex = films.indexOfFirst { it.slug == selectedFilmSlug }.coerceAtLeast(0)
    val haptics = LocalHapticFeedback.current
    val film = films[selectedIndex]
    val showArtwork = LocalDensity.current.fontScale < 1.6f
    Card(onClick = { onOpenFilm(film.slug) },
        colors = CardDefaults.cardColors(containerColor = Color(0xFF0F141C), contentColor = Color.White)) {
        if (showArtwork) {
            if (reduceMotion) EditorialArtwork(film)
            else Crossfade(film, animationSpec = skydownTween(180), label = "Editorial still") { EditorialArtwork(it) }
        }
        Row(Modifier.fillMaxWidth().heightIn(min = 48.dp).padding(12.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text(film.title, fontFamily = SkydownFonts.editorial, fontSize = 33.sp, lineHeight = 38.sp)
                Text(stringResource(R.string.home_public_project_hint),
                    style = MaterialTheme.typography.bodyMedium, color = Color.White.copy(alpha = 0.82f))
            }
            Icon(Icons.AutoMirrored.Filled.OpenInNew, contentDescription = null)
        }
    }
    // On chapter re-entry start at the restored selection, not the first off-screen chip.
    LazyRow(state = rememberLazyListState(initialFirstVisibleItemIndex = selectedIndex),
        horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        items(films, key = { it.slug }) { candidate ->
            val selected = candidate.slug == film.slug
            FilterChip(selected = selected, onClick = {
                if (!selected) {
                    onSelectFilm(candidate.slug)
                    haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                }
            }, label = { Text(candidate.title) },
                leadingIcon = if (selected) {
                    { Icon(Icons.Default.Check, contentDescription = null, modifier = Modifier.size(18.dp)) }
                } else null, modifier = Modifier.heightIn(min = 48.dp))
        }
    }
}

@Composable
private fun EditorialArtwork(film: EditorialFilm) {
    Box(Modifier.fillMaxWidth().aspectRatio(2f)) {
        Image(painterResource(film.still), contentDescription = null, modifier = Modifier.matchParentSize(),
            contentScale = ContentScale.Crop)
        Box(Modifier.matchParentSize().background(Brush.verticalGradient(
            0.5f to Color.Transparent, 1f to Color.Black.copy(alpha = 0.65f))))
    }
}
