package com.nash.skyos.ui.component

import androidx.compose.foundation.BorderStroke
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.gestures.snapping.rememberSnapFlingBehavior
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.TransformOrigin
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.unit.dp
import com.nash.skyos.data.ArtistPagesStore

/** iOS MusicArtistSelector dimensions and selection semantics. */
@Composable
fun MusicArtistRail(artists: List<String>, selectedArtist: String, onSelect: (String) -> Unit) {
    val pages by ArtistPagesStore.pages.collectAsState()
    val listState = rememberLazyListState()
    val reduceMotion = rememberSkydownReduceMotion()
    LaunchedEffect(selectedArtist, artists.isEmpty()) {
        val index = artists.indexOf(selectedArtist)
        if (index < 0) return@LaunchedEffect
        val layout = listState.layoutInfo
        val visible = layout.visibleItemsInfo.firstOrNull { it.index == index }
        if (visible == null || visible.offset < layout.viewportStartOffset ||
            visible.offset + visible.size > layout.viewportEndOffset) {
            if (reduceMotion || layout.visibleItemsInfo.isEmpty()) listState.scrollToItem(index)
            else listState.animateScrollToItem(index)
        }
    }
    LazyRow(state = listState, flingBehavior = rememberSnapFlingBehavior(listState),
        modifier = Modifier.testTag("music.artist.discovery_rail"),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        items(artists, key = { it }) { artist ->
            val chosen = artist == selectedArtist
            val interaction = remember(artist) { MutableInteractionSource() }
            val page = com.nash.skyos.data.ArtistPageCatalog.resolve(pages, artist)
            val color by animateColorAsState(if (chosen) MaterialTheme.colorScheme.primary.copy(alpha = .10f)
                else androidx.compose.ui.graphics.Color.Transparent,
                if (reduceMotion) snap() else skydownTween(SkydownMotionTokens.statusEnterDurationMillis), label = "artistSelectionLight")
            val rim by animateColorAsState(MaterialTheme.colorScheme.primary.copy(alpha = if (chosen) .55f else 0f),
                if (reduceMotion) snap() else skydownTween(SkydownMotionTokens.statusEnterDurationMillis), label = "artistSelectionRim")
            val markerProgress by animateFloatAsState(if (chosen) 1f else 0f,
                if (reduceMotion) snap() else skydownTween(SkydownMotionTokens.microInteractionMillis),
                label = "artistSelectionMarker")
            Surface(onClick = { onSelect(artist) }, interactionSource = interaction,
                shape = RoundedCornerShape(SkydownUiTokens.cardCornerRadius),
                color = color,
                border = BorderStroke(1.5.dp, rim),
                modifier = Modifier.testTag("music.artist.select.$artist")
                    .skydownPressable(interaction, pressedScale = SkydownActionTokens.pressedScale)
                    .semantics { selected = chosen }) {
                Column(modifier = Modifier.padding(10.dp).width(132.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Box(modifier = Modifier.size(112.dp).clip(RoundedCornerShape(14.dp)), contentAlignment = Alignment.Center) {
                        val image = page?.profileImageURL?.takeIf { it.isNotBlank() } ?: page?.heroImageURL
                        MusicArtworkThumbnail(url = image, modifier = Modifier.matchParentSize())
                        Surface(shape = androidx.compose.foundation.shape.CircleShape,
                            color = MaterialTheme.colorScheme.surface,
                            modifier = Modifier.align(Alignment.BottomEnd).padding(6.dp).graphicsLayer {
                                alpha = markerProgress.coerceIn(0f, 1f)
                                val scale = if (reduceMotion) 1f else 0.72f + 0.28f * alpha
                                transformOrigin = TransformOrigin(1f, 1f)
                                scaleX = scale
                                scaleY = scale
                            }) {
                            Icon(Icons.Default.CheckCircle, contentDescription = null,
                                modifier = Modifier.padding(6.dp), tint = MaterialTheme.colorScheme.onSurface)
                        }
                    }
                    Text(artist, style = MaterialTheme.typography.titleMedium)
                }
            }
        }
    }
}
