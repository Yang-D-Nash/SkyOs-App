package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.unit.dp
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.selected

/** Same selection order and explicit size choice as iOS MerchBuyerSelection. */
@Composable
fun MerchBuyerPickers(colors: List<String>, sizes: List<String>, color: String, size: String,
    onColorChange: (String) -> Unit, onSizeChange: (String) -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        if (colors.isNotEmpty()) {
            MerchChoice(stringResource(R.string.buyer_color), color, colors, false, onColorChange, "shop.detail.color_picker")
            if (colors.size == 1) Text("Aktuell ist eine Farbe hinterlegt.", style = MaterialTheme.typography.bodySmall)
        }
        if (sizes.isEmpty()) Text("Für diese Auswahl sind noch keine Größen hinterlegt.",
            style = MaterialTheme.typography.bodySmall)
        else MerchChoice(stringResource(R.string.buyer_size), size, sizes, true, onSizeChange, "shop.detail.size_picker")
    }
}

@Composable
private fun MerchChoice(title: String, value: String, options: List<String>, placeholder: Boolean,
    onChange: (String) -> Unit, tag: String) {
    val prompt = stringResource(if (placeholder) R.string.buyer_choose_size else R.string.buyer_choose_color)
    Column(Modifier.fillMaxWidth().testTag(tag), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Text("$title: ${value.ifBlank { prompt }}", style = MaterialTheme.typography.labelLarge)
        val largeText = LocalDensity.current.fontScale >= 1.5f
        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            options.forEach { option ->
                FilterChip(selected = option == value, onClick = { onChange(option) },
                    label = { Text(option) },
                    leadingIcon = if (option == value) { { Icon(Icons.Default.Check, contentDescription = null) } } else null,
                    modifier = (if (largeText) Modifier.fillMaxWidth() else Modifier.widthIn(min = 96.dp)).heightIn(min = 48.dp))
            }
        }
    }
}
