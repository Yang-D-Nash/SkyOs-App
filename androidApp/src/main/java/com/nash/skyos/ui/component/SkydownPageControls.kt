package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowLeft
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowRight
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import com.nash.skyos.R

/** Explicit bounded page changes, never scroll-triggered loading or append. */
@Composable
internal fun SkydownPageControls(page: Int, pageCount: Int, onPageChange: (Int) -> Unit, modifier: Modifier = Modifier) {
    val count = pageCount.coerceAtLeast(1)
    val current = page.coerceIn(0, count - 1)
    val previous = stringResource(R.string.pagination_previous)
    val next = stringResource(R.string.pagination_next)
    val pageLabel = stringResource(R.string.pagination_page)
    Row(modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
        TextButton(onClick = { onPageChange((current - 1).coerceAtLeast(0)) }, enabled = current > 0,
            modifier = Modifier.size(SkydownActionTokens.minimumTarget)) {
            Icon(Icons.AutoMirrored.Filled.KeyboardArrowLeft, contentDescription = previous)
        }
        Text("${current + 1} / $count", style = MaterialTheme.typography.bodySmall,
            modifier = Modifier.semantics { contentDescription = "$pageLabel ${current + 1} / $count" })
        TextButton(onClick = { onPageChange((current + 1).coerceAtMost(count - 1)) }, enabled = current < count - 1,
            modifier = Modifier.size(SkydownActionTokens.minimumTarget)) {
            Icon(Icons.AutoMirrored.Filled.KeyboardArrowRight, contentDescription = next)
        }
    }
}
