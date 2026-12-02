package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle

/** Read-only full-width facts. Long identifiers/addresses wrap rather than compete with labels. */
@Composable
fun OrderMetadataLine(label: String, value: String) {
    Column(Modifier.fillMaxWidth().padding(vertical = 3.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
        Text(label, style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
        SelectionContainer { Text(value, Modifier.fillMaxWidth(), style = MaterialTheme.typography.bodyLarge) }
    }
}
