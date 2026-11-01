package com.nash.skyos.ui.component

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.expandVertically
import androidx.compose.animation.shrinkVertically
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material3.Icon
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp

@Composable
fun DirectChatSupportLinks(canSupport: Boolean, owner: Boolean,
    onFAQ: () -> Unit, onSupport: (String) -> Unit, onModeration: () -> Unit) {
    var expanded by rememberSaveable { mutableStateOf(false) }
    val reduceMotion = rememberSkydownReduceMotion()
    Column {
        OutlinedButton(onClick = { expanded = !expanded }, modifier = Modifier.fillMaxWidth().heightIn(min = 44.dp)
            .semantics { stateDescription = if (expanded) "Ausgeklappt" else "Eingeklappt" }) {
            Row {
                Text("Hilfe & Support", modifier = Modifier.weight(1f))
                Icon(if (expanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore, null)
            }
        }
        AnimatedVisibility(expanded,
            enter = expandVertically(animationSpec = skydownTween(if (reduceMotion) 0 else 240)),
            exit = shrinkVertically(animationSpec = skydownTween(if (reduceMotion) 0 else 240))) {
            Column {
                TextButton(onClick = onFAQ) { Text("FAQ-Helfer · sofortige App-Hilfe") }
                TextButton(onClick = { onSupport("listMine") }) { Text("Kontakt & Support") }
                if (canSupport) TextButton(onClick = { onSupport("assigned") }) { Text("Support-Arbeitsplatz") }
                if (owner) TextButton(onClick = { onSupport("queue") }) { Text("Support-Eingang") }
                if (owner) TextButton(onClick = onModeration) { Text("Chat-Meldungen & Betrieb") }
            }
        }
    }
}
