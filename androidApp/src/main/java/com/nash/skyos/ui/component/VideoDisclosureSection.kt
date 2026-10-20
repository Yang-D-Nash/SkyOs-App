package com.nash.skyos.ui.component

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

/** Caller owns expansion so hero destinations can reveal the corresponding section. */
@Composable
fun VideoDisclosureSection(title: String, expanded: Boolean, onToggle: () -> Unit,
    content: @Composable () -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
        OutlinedButton(onClick = onToggle, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)) {
            Text(title, modifier = Modifier.weight(1f), style = MaterialTheme.typography.titleMedium)
            Text(if (expanded) "−" else "+")
        }
        AnimatedVisibility(expanded) { Column { content() } }
    }
}
