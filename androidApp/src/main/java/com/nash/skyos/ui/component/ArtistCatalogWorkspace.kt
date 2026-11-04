package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.key
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import androidx.compose.runtime.saveable.listSaver
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.model.ArtistCatalogPane
import com.nash.skyos.ui.model.ArtistCatalogWorkspaceState

/** UI retention only. The catalog above this leaf keeps its model, modal and media owner mounted. */
@Composable
internal fun ArtistCatalogWorkspace(state: ArtistCatalogWorkspaceState, onSelect: (ArtistCatalogPane) -> Unit,
    songs: @Composable () -> Unit, videos: @Composable () -> Unit) {
    key(state.contextID) {
        val retained = rememberSaveableStateHolder()
        Column(Modifier.fillMaxWidth().testTag("artist.workspace"),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable)) {
            Text(stringResource(R.string.artist_workspace_title), style = MaterialTheme.typography.titleLarge,
                modifier = Modifier.semantics { heading() })
            BoxWithConstraints(Modifier.fillMaxWidth()) {
                val stacked = maxWidth < 320.dp || LocalDensity.current.fontScale >= 1.3f
                if (stacked) Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    ArtistCatalogPane.entries.forEach { pane ->
                        FilterChip(selected = state.pane == pane, onClick = { onSelect(pane) },
                            leadingIcon = if (state.pane == pane) ({ Icon(Icons.Default.Check, null) }) else null,
                            label = { Text(artistCatalogPaneTitle(pane)) },
                            modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp).testTag("artist.workspace.${pane.rawValue}"))
                    }
                } else SingleChoiceSegmentedButtonRow(Modifier.fillMaxWidth()) {
                    ArtistCatalogPane.entries.forEachIndexed { index, pane ->
                        SegmentedButton(selected = state.pane == pane, onClick = { onSelect(pane) },
                            shape = SegmentedButtonDefaults.itemShape(index, ArtistCatalogPane.entries.size),
                            modifier = Modifier.heightIn(min = 48.dp).testTag("artist.workspace.${pane.rawValue}")) {
                            Text(artistCatalogPaneTitle(pane))
                        }
                    }
                }
            }
            Text(stringResource(if (state.pane == ArtistCatalogPane.Songs) R.string.artist_workspace_songs_hint
                else R.string.artist_workspace_videos_hint), style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant)
            retained.SaveableStateProvider(state.pane.rawValue) {
                // No crossfade containing two feature/player trees; saved presentation returns per pane.
                when (state.pane) {
                    ArtistCatalogPane.Songs -> songs()
                    ArtistCatalogPane.Videos -> videos()
                }
            }
        }
    }
}

@Composable
private fun artistCatalogPaneTitle(pane: ArtistCatalogPane): String = stringResource(
    if (pane == ArtistCatalogPane.Songs) R.string.artist_workspace_songs else R.string.artist_workspace_videos)

/** Restore untrusted saved values through the SDK-free state contract before entering this page. */
internal fun artistCatalogWorkspaceSaver(contextID: String) = listSaver<ArtistCatalogWorkspaceState, Any>(
    save = { listOf(it.contextID, it.pane.rawValue, it.trackLimit) },
    restore = { values -> ArtistCatalogWorkspaceState.restore(
        contextID = values.getOrNull(0) as? String ?: "",
        paneRaw = values.getOrNull(1) as? String,
        trackLimit = values.getOrNull(2) as? Int,
    ).enter(contextID) },
)
