package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.foundation.BorderStroke
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.theme.skydownCardBackground

@Composable
fun DirectChatNotice(message: String) {
    var expanded by remember(message) { mutableStateOf(false) }
    Surface(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp).semantics { liveRegion = LiveRegionMode.Polite },
        color = MaterialTheme.colorScheme.error.copy(alpha = 0.08f).compositeOver(MaterialTheme.colorScheme.skydownCardBackground()),
        contentColor = MaterialTheme.colorScheme.error,
        shape = RoundedCornerShape(14.dp), border = BorderStroke(1.dp, MaterialTheme.colorScheme.error.copy(alpha = 0.35f))) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                key(message) { SkydownLottieAccent(SkydownLottieCue.Attention, MaterialTheme.colorScheme.error, Modifier.size(20.dp)) }
                Text("Aktion nicht bestätigt", style = MaterialTheme.typography.titleSmall, modifier = Modifier.semantics { heading() })
            }
            TextButton(onClick = { expanded = true }, modifier = Modifier.heightIn(min = 48.dp)) { Text("Details anzeigen") }
            Text("Prüfe die Erklärung, bevor du erneut sendest oder eine Aktion wiederholst.", style = MaterialTheme.typography.bodySmall)
            key(message) { SelectionContainer {
                Text(message, style = MaterialTheme.typography.bodySmall,
                    modifier = Modifier.heightIn(max = 160.dp).verticalScroll(rememberScrollState()))
            } }
        }
    }
    if (expanded) AlertDialog(onDismissRequest = { expanded = false }, title = { Text("Aktion nicht bestätigt") },
        text = { SelectionContainer { Text(message, modifier = Modifier.heightIn(max = 360.dp).verticalScroll(rememberScrollState())) } },
        confirmButton = { TextButton(onClick = { expanded = false }) { Text("Schließen") } })
}
