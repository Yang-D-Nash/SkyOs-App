package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.PlayCircle
import androidx.compose.material3.*
import androidx.compose.runtime.*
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
        expanded = expanded, onToggle = { expanded = !expanded },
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
                results.take(limit).forEachIndexed { index, work ->
                    OutlinedButton(onClick = { onOpen(work.openUrl) },
                        modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp),
                        shape = MaterialTheme.shapes.medium) {
                        Text((index + 1).toString().padStart(2, '0'), style = MaterialTheme.typography.labelSmall)
                        Spacer(Modifier.width(12.dp))
                        Text(work.title, modifier = Modifier.weight(1f), style = MaterialTheme.typography.labelLarge)
                        Spacer(Modifier.width(12.dp))
                        Icon(Icons.Default.PlayCircle, contentDescription = null)
                    }
                }
                if (results.size > limit) TextButton(onClick = { limit += 4 },
                    modifier = Modifier.heightIn(min = 48.dp)) { Text(stringResource(R.string.collaboration_portfolio_more)) }
                if (query.isNotEmpty()) TextButton(onClick = { query = ""; limit = 4 },
                    modifier = Modifier.heightIn(min = 48.dp)) { Text(stringResource(R.string.collaboration_portfolio_reset)) }
            }
        }
    }
}
