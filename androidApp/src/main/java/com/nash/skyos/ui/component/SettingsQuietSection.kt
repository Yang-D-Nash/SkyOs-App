package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

/**
 * SKYDOWN Deep, Phase 7: Einstellungen ruhig – keine Box. Gruppen trennt eine an den Enden
 * auslaufende Lichtlinie (iOS: `SettingsSectionCard`).
 */
@Composable
fun SettingsQuietSection(content: @Composable ColumnScope.() -> Unit) {
    val line = MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f)
    Column(Modifier.fillMaxWidth()) {
        Box(Modifier.fillMaxWidth().height(1.dp)
            .background(Brush.horizontalGradient(listOf(Color.Transparent, line, Color.Transparent))))
        Column(Modifier.fillMaxWidth().padding(top = SkydownUiTokens.stackSpacingComfortable),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact), content = content)
    }
}
