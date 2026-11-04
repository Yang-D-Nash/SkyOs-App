package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.unit.dp
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R
import com.nash.skyos.data.ArtistPageUi
import com.nash.skyos.ui.model.ArtistMediaHandoffState
import com.nash.skyos.ui.model.ArtistMediaLink

/** Verified public credits only. Unknown/ambiguous names remain readable but do not open a guessed page. */
@Composable
internal fun VideoArtistLinks(credits: List<String>, pages: List<ArtistPageUi>, onOpen: (ArtistMediaLink) -> Unit) {
    val links = ArtistMediaHandoffState.links(credits, pages)
    if (links.isEmpty()) return
    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Text(stringResource(R.string.artist_media_links_title), style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant)
        links.forEach { link ->
            if (link.pageID == null) Text(link.title, style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant)
            else TextButton(onClick = { onOpen(link) }, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)
                .testTag("video.artist.open.${link.pageID}")) {
                Text(link.title, modifier = Modifier.weight(1f))
                Icon(Icons.AutoMirrored.Filled.ArrowForward, contentDescription = stringResource(R.string.artist_media_open_hint))
            }
        }
    }
}
