package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import com.nash.skyos.data.ManualFulfillmentPresentation

@Composable
fun ManualFulfillmentStatusPicker(value: String, saved: String, enabled: Boolean, onChange: (String) -> Unit) {
    var expanded by remember { mutableStateOf(false) }
    Column {
        Text("Gespeichert: ${ManualFulfillmentPresentation.title(saved)}", style = MaterialTheme.typography.bodySmall)
        Box {
            OutlinedButton(onClick = { expanded = true }, enabled = enabled, modifier = Modifier.fillMaxWidth()) {
                Text("Bearbeitung: ${ManualFulfillmentPresentation.title(value)}")
            }
            DropdownMenu(expanded, onDismissRequest = { expanded = false }) {
                ManualFulfillmentPresentation.choices(saved).forEach { stage ->
                    DropdownMenuItem(text = { Text(ManualFulfillmentPresentation.title(stage)) }, onClick = { expanded = false; onChange(stage) }, enabled = enabled)
                }
            }
        }
    }
}

@Composable
fun ManualFulfillmentCarrierPicker(value: String, enabled: Boolean, onChange: (String) -> Unit) {
    var expanded by remember { mutableStateOf(false) }
    Box {
        OutlinedButton(onClick = { expanded = true }, enabled = enabled, modifier = Modifier.fillMaxWidth()) {
            Text("Versanddienstleister: ${ManualFulfillmentPresentation.carrierTitle(value)}")
        }
        DropdownMenu(expanded, onDismissRequest = { expanded = false }) {
            ManualFulfillmentPresentation.carriers.forEach { carrier ->
                DropdownMenuItem(text = { Text(ManualFulfillmentPresentation.carrierTitle(carrier)) }, onClick = { expanded = false; onChange(carrier) }, enabled = enabled)
            }
        }
    }
}
