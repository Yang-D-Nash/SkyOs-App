package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp

/** Read-only customer information; no payment or fulfillment state is inferred here. */
@Composable
fun OrderMetadataLine(label: String, value: String) {
    val stacked = LocalDensity.current.fontScale >= 1.5f
    val labelContent: @Composable (Modifier) -> Unit = { modifier ->
        Text(label, modifier, style = MaterialTheme.typography.labelMedium,
            color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
    val valueContent: @Composable (Modifier) -> Unit = { modifier ->
        SelectionContainer(modifier) {
            Text(value, Modifier.fillMaxWidth(), style = MaterialTheme.typography.bodyMedium,
                textAlign = if (stacked) TextAlign.Start else TextAlign.End)
        }
    }
    if (stacked) {
        Column(Modifier.fillMaxWidth().padding(vertical = 3.dp), Arrangement.spacedBy(4.dp)) {
            labelContent(Modifier.fillMaxWidth())
            valueContent(Modifier.fillMaxWidth())
        }
    } else {
        Row(Modifier.fillMaxWidth().padding(vertical = 3.dp), Arrangement.spacedBy(12.dp)) {
            labelContent(Modifier.weight(1f))
            valueContent(Modifier.weight(1f))
        }
    }
}
