package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import com.nash.skyos.ui.component.SkydownPremiumSwitch
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.skydownPanelSurface

@Composable
internal fun SettingsToggleRow(
    title: String,
    body: String,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .skydownPanelSurface(
                accent = MaterialTheme.colorScheme.primary,
                cornerRadius = SkydownUiTokens.messageBubbleRadius,
                shadowRadius = SkydownUiTokens.elevationRaised,
                shadowYOffset = SkydownUiTokens.stackSpacingTick,
            )
            .padding(
                horizontal = SkydownUiTokens.cardPadding,
                vertical = SkydownUiTokens.stackSpacingCompact,
            ),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Column(
            modifier = Modifier.weight(1f),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano),
        ) {
            Text(
                text = title,
                fontWeight = FontWeight.SemiBold,
            )
            Text(
                text = body,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
            )
        }
        SkydownPremiumSwitch(
            checked = checked,
            onCheckedChange = onCheckedChange,
            enabled = enabled,
        )
    }
}
