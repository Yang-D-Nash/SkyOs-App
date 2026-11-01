package com.nash.skyos.ui.screen

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import com.nash.skyos.ui.component.SkydownUiTokens

@Composable
internal fun AppearanceChoiceRow(
    title: String,
    selected: Boolean,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    SettingsSelectableRow(
        selected = selected,
        onClick = onClick,
        modifier = modifier
            .fillMaxWidth()
            .semantics { role = Role.RadioButton },
        accent = MaterialTheme.colorScheme.primary,
        cornerRadius = SkydownUiTokens.messageBubbleRadius,
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(
                    horizontal = SkydownUiTokens.cardPadding,
                    vertical = SkydownUiTokens.stackSpacingCompact,
                ),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                text = title,
                fontWeight = FontWeight.SemiBold,
                color = MaterialTheme.colorScheme.onSurface,
            )
            SettingsSelectionDot(selected = selected)
        }
    }
}

@Composable
private fun SettingsSelectionDot(
    selected: Boolean,
    modifier: Modifier = Modifier,
) {
    Box(
        modifier = modifier
            .size(SkydownUiTokens.selectionIndicatorSize)
            .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
            .background(
                if (selected) {
                    MaterialTheme.colorScheme.primary.copy(alpha = 0.16f)
                } else {
                    MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.38f)
                },
            )
            .border(
                width = SkydownUiTokens.elevationHairline,
                color = if (selected) {
                    MaterialTheme.colorScheme.primary.copy(alpha = 0.52f)
                } else {
                    MaterialTheme.colorScheme.outline.copy(alpha = 0.24f)
                },
                shape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
            ),
        contentAlignment = Alignment.Center,
    ) {
        if (selected) {
            Box(
                modifier = Modifier
                    .size(SkydownUiTokens.selectionIndicatorDotSize)
                    .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
                    .background(MaterialTheme.colorScheme.primary),
            )
        }
    }
}
