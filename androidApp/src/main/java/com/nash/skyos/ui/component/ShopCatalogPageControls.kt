package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.unit.dp

@Composable
fun ShopCatalogPageControls(page: Int, pageCount: Int, onPrevious: () -> Unit, onNext: () -> Unit) {
    Row(Modifier.fillMaxWidth().testTag("shop.catalog.pages"),
        horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
        TextButton(onClick = onPrevious, enabled = page > 0, modifier = Modifier.heightIn(min = 48.dp)) { Text("Zurück") }
        Text("${page + 1} / $pageCount", style = MaterialTheme.typography.bodySmall)
        TextButton(onClick = onNext, enabled = page + 1 < pageCount, modifier = Modifier.heightIn(min = 48.dp)) { Text("Weiter") }
    }
}
