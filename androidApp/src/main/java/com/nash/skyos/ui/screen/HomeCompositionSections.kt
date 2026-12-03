package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.animation.animateContentSize
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Checkroom
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.Mic
import androidx.compose.material.icons.filled.Movie
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownPanelAppearance
import com.nash.skyos.ui.component.skydownContentSizeRevealSpec

/** Destination shortcuts, not another tab system or a second media player. */
@OptIn(ExperimentalLayoutApi::class)
@Composable
internal fun HomeDestinationAccess(onOpenFilm: () -> Unit, onOpenPieces: () -> Unit, onOpenStudio: (() -> Unit)?) {
    // Normale Schrift: fotografische Kapitel. Große Schrift: lesbare Liste.
    if (LocalDensity.current.fontScale <= 1.3f) {
        val film = androidx.compose.ui.res.stringResource(R.string.home_composition_film)
        val pieces = androidx.compose.ui.res.stringResource(R.string.home_composition_pieces)
        val studio = androidx.compose.ui.res.stringResource(R.string.home_composition_studio)
        val filmDetail = androidx.compose.ui.res.stringResource(R.string.home_destination_film_detail)
        val piecesDetail = androidx.compose.ui.res.stringResource(R.string.home_destination_shop_detail)
        val studioDetail = androidx.compose.ui.res.stringResource(R.string.home_destination_studio_detail)
        HomeChapterRail(listOfNotNull(
            HomeChapter("video", film, filmDetail, R.drawable.skydown_chapter_film, onOpenFilm),
            HomeChapter("shop", pieces, piecesDetail, R.drawable.skydown_chapter_pieces, onOpenPieces),
            onOpenStudio?.let { HomeChapter("studio", studio, studioDetail, R.drawable.skydown_chapter_studio, it) },
        ))
        return
    }
    BoxWithConstraints(Modifier.fillMaxWidth().testTag("home.destinations")) {
        val compact = maxWidth >= 320.dp && LocalDensity.current.fontScale <= 1.15f
        FlowRow(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp), maxItemsInEachRow = if (compact) 3 else 1) {
            val destinations = listOf(
                Triple(R.string.home_composition_film, Icons.Default.Movie, onOpenFilm),
                Triple(R.string.home_composition_pieces, Icons.Default.Checkroom, onOpenPieces),
            ) + listOfNotNull(onOpenStudio?.let { Triple(R.string.home_composition_studio, Icons.Default.Mic, it) })
            destinations.forEach { (label, icon, action) ->
                val detail = when (label) {
                    R.string.home_composition_film -> R.string.home_destination_film_detail
                    R.string.home_composition_pieces -> R.string.home_destination_shop_detail
                    else -> R.string.home_destination_studio_detail
                }
                HomeDestinationButton(label, detail, icon, compact, action,
                    Modifier.weight(1f).testTag("home.destination." + when (label) {
                        R.string.home_composition_film -> "video"
                        R.string.home_composition_pieces -> "shop"
                        else -> "studio"
                    }))
            }
        }
    }
}

@Composable
internal fun HomeMediaSelection(showVideo: Boolean, onSelectVideo: (Boolean) -> Unit) {
    HomeMediaLaneSwitch(showVideo, onSelectVideo)
}

/** Only composes existing feature controls; expansion is owned and account-scoped by Home. */
@Composable
internal fun HomeCompositionDisclosure(
    title: String, summary: String, expanded: Boolean, onToggle: () -> Unit,
    tag: String, canCollapse: Boolean = true, content: @Composable () -> Unit,
) {
    val stateLabel = stringResource(if (expanded) R.string.home_composition_expanded else R.string.home_composition_collapsed)
    SkydownCard(modifier = Modifier.animateContentSize(skydownContentSizeRevealSpec(200)), appearance = SkydownPanelAppearance.Quiet) {
        val header: @Composable () -> Unit = {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Text(title, style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.onSurface)
                    if (summary.isNotBlank()) Text(summary, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
                if (canCollapse) Icon(if (expanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore, null)
            }
        }
        if (canCollapse || !expanded) TextButton(onClick = onToggle,
            modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp).testTag(tag)
                .semantics { stateDescription = stateLabel }) {
            header()
        } else {
            Column(Modifier.fillMaxWidth().testTag(tag)) { header() }
        }
        // One branch, no crossfade containing competing feature/player trees.
        if (expanded) content()
    }
}

@Composable
internal fun HomeArtistLinksAccess(expanded: Boolean, onToggle: () -> Unit, content: @Composable () -> Unit) {
    val stateLabel = stringResource(if (expanded) R.string.home_composition_expanded else R.string.home_composition_collapsed)
    Column(Modifier.fillMaxWidth().animateContentSize(skydownContentSizeRevealSpec(200))) {
        TextButton(onClick = onToggle, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)
            .testTag("home.artist_links.expand").semantics { stateDescription = stateLabel }) {
            Text(stringResource(R.string.home_artist_links_title), Modifier.weight(1f))
            Icon(if (expanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore, null)
        }
        if (expanded) content()
    }
}
