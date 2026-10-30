package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.PlayCircle
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.resolveYouTubeVideoId
import com.nash.skyos.ui.model.VideoCatalogSearch
import com.nash.skyos.ui.model.VideoHubItem

/** Presentation of loaded explicit public credits, never inferred identity or ownership. */
@Composable
fun CollaborationPortfolio(artistId: String, works: List<VideoHubItem>, onOpen: (String) -> Unit) {
    var expanded by rememberSaveable(artistId) { mutableStateOf(false) }
    var query by rememberSaveable(artistId) { mutableStateOf("") }
    var limit by rememberSaveable(artistId) { mutableIntStateOf(4) }
    val uniqueWorks = remember(works) {
        works.filter { it.isPublic && resolveYouTubeVideoId(it.openUrl) != null }
            .distinctBy { resolveYouTubeVideoId(it.openUrl) }
    }
    val results = remember(uniqueWorks, query) {
        uniqueWorks.filter { VideoCatalogSearch.matches(query, it.title + " " + it.notes.ifBlank { it.projectName }) }
    }
    LaunchedEffect(works) { limit = 4 }
    VideoDisclosureSection(
        title = "${stringResource(R.string.collaboration_works)} · ${uniqueWorks.size}",
        expanded = expanded, onToggle = { expanded = !expanded; if (!expanded) limit = 4 },
    ) {
        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            if (uniqueWorks.isEmpty()) {
                Text(stringResource(R.string.collaboration_portfolio_pending), style = MaterialTheme.typography.bodySmall)
            } else {
                OutlinedTextField(value = query, onValueChange = { query = it; limit = 4 },
                    label = { Text(stringResource(R.string.collaboration_portfolio_search)) },
                    singleLine = true, modifier = Modifier.fillMaxWidth())
                Text("${stringResource(R.string.collaboration_portfolio_results)}: ${results.size}",
                    style = MaterialTheme.typography.bodySmall)
                if (results.isEmpty()) Text(stringResource(R.string.collaboration_portfolio_no_results))
                results.take(limit).forEach { work ->
                    PortfolioWorkRow(work, onOpen)
                }
                if (results.size > limit) TextButton(onClick = { limit += 4 },
                    modifier = Modifier.heightIn(min = 48.dp)) { Text(stringResource(R.string.collaboration_portfolio_more)) }
                if (query.isNotEmpty()) TextButton(onClick = { query = ""; limit = 4 },
                    modifier = Modifier.heightIn(min = 48.dp)) { Text(stringResource(R.string.collaboration_portfolio_reset)) }
            }
        }
    }
}
