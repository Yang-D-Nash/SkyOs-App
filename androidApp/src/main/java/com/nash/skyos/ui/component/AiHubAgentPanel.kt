package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Bolt
import androidx.compose.material.icons.filled.Close
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.skydownAccentMystic

/**
 * Phase 9: der Agent als Panel über dem einen KI-Chat (iOS: `AIHubAgentPanel`) – volle Agent-Funktion,
 * aber kein eigener Bereich mehr. Schließen führt zum Chat zurück.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AiHubAgentPanel(onClose: () -> Unit, content: @Composable ColumnScope.() -> Unit) {
    ModalBottomSheet(onDismissRequest = onClose, sheetState = rememberSkydownSheetState(skipPartiallyExpanded = true),
        shape = skydownPremiumSheetShape(), containerColor = skydownPremiumSheetContainerColor(),
        dragHandle = { SkydownPremiumSheetDragHandle() }) {
        Column(Modifier.fillMaxWidth().fillMaxHeight(0.94f).testTag("ai.agent.panel")) {
            Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp), verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Icon(Icons.Default.Bolt, null, tint = MaterialTheme.colorScheme.skydownAccentMystic())
                Text(stringResource(R.string.ai_hub_mode_agent), style = MaterialTheme.typography.titleMedium, modifier = Modifier.weight(1f))
                IconButton(onClick = onClose, modifier = Modifier.testTag("ai.agent.panel.close")) {
                    Icon(Icons.Default.Close, stringResource(R.string.ai_hub_back_to_chat))
                }
            }
            content()
        }
    }
}
