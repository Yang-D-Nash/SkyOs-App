package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownSectionHeadlineTextStyle

/** Summary of an explicitly submitted report, never a private-chat browser. */
@Composable
fun ChatModerationReportCard(reason: String, status: String, date: String, busy: Boolean, onOpen: () -> Unit, modifier: Modifier = Modifier) {
    SkydownCard(modifier.fillMaxWidth(), appearance = SkydownPanelAppearance.Quiet, contentPadding = PaddingValues(16.dp)) {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
            Text(when (status) { "open" -> "Zu prüfen"; "resolved" -> "Bearbeitet"; else -> "Status prüfen" },
                style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
            Text(reason, style = SkydownSectionHeadlineTextStyle)
            Text(date, style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
            BrandActionButton("Meldung prüfen", onOpen, MaterialTheme.colorScheme.primary, filled = false,
                enabled = !busy, modifier = Modifier.fillMaxWidth())
        }
    }
}
