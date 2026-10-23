package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.unit.dp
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
            MerchChoice("Farbe", color, colors, false, onColorChange, "shop.detail.color_picker")
            if (colors.size == 1) Text("Aktuell ist eine Farbe hinterlegt.", style = MaterialTheme.typography.bodySmall)
        }
        if (sizes.isEmpty()) Text("Für diese Auswahl sind noch keine Größen hinterlegt.",
            style = MaterialTheme.typography.bodySmall)
        else MerchChoice("Größe", size, sizes, true, onSizeChange, "shop.detail.size_picker")
    }
}

@Composable
private fun MerchChoice(title: String, value: String, options: List<String>, placeholder: Boolean,
    onChange: (String) -> Unit, tag: String) {
    var expanded by remember(options) { mutableStateOf(false) }
    Box {
        OutlinedButton(onClick = { expanded = true },
            modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp).testTag(tag)) {
            Text("$title: ${value.ifBlank { if (placeholder) "Größe wählen" else "Farbe wählen" }}",
                modifier = Modifier.weight(1f))
            Icon(Icons.Default.ExpandMore, contentDescription = null, modifier = Modifier.size(20.dp))
        }
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            if (placeholder) DropdownMenuItem(text = { Text("Größe wählen") }, onClick = { expanded = false; onChange("") })
            options.forEach { option -> DropdownMenuItem(text = { Text(option) },
                modifier = Modifier.semantics { selected = option == value },
                trailingIcon = { if (option == value) Icon(Icons.Default.Check, contentDescription = null) },
                onClick = { expanded = false; onChange(option) }) }
        }
    }
}
