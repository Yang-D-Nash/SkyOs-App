package com.nash.skyos.ui.screen

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.skydownCapsuleSurface

// Stateless feature selection surfaces; state and actions are supplied by the parent.
@Composable
internal fun SettingsSegmentSurface(
    selected: Boolean,
    onClick: () -> Unit,
    text: String,
    modifier: Modifier = Modifier,
    centerLabel: Boolean = false,
    accent: Color = MaterialTheme.colorScheme.primary,
) {
    Surface(
        onClick = onClick,
        modifier = modifier.skydownCapsuleSurface(
            accent = if (selected) accent else MaterialTheme.colorScheme.secondary,
            shape = RoundedCornerShape(SkydownUiTokens.compactRadius),
        ),
        shape = RoundedCornerShape(SkydownUiTokens.compactRadius),
        color = Color.Transparent,
        border = if (!selected) {
            BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.18f))
        } else {
            null
        },
    ) {
        if (centerLabel) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(
                        horizontal = SkydownUiTokens.segmentCenteredHorizontalPadding,
                        vertical = SkydownUiTokens.segmentCenteredVerticalPadding,
                    ),
                contentAlignment = Alignment.Center,
            ) {
                Text(
                    text = text,
                    style = MaterialTheme.typography.labelLarge,
                    color = MaterialTheme.colorScheme.onSurface,
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis,
                )
            }
        } else {
            Text(
                text = text,
                modifier = Modifier.padding(
                    horizontal = SkydownUiTokens.segmentHorizontalPadding,
                    vertical = SkydownUiTokens.segmentVerticalPadding,
                ),
                style = MaterialTheme.typography.labelLarge,
                color = MaterialTheme.colorScheme.onSurface,
            )
        }
    }
}

@Composable
internal fun SettingsSelectableRow(
    selected: Boolean,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    accent: Color = MaterialTheme.colorScheme.primary,
    cornerRadius: Dp = SkydownUiTokens.denseRadius,
    solidSelected: Boolean = false,
    content: @Composable () -> Unit,
) {
    val shape = RoundedCornerShape(cornerRadius)
    Surface(
        onClick = onClick,
        modifier = modifier.skydownCapsuleSurface(
            accent = if (selected) accent else MaterialTheme.colorScheme.secondary,
            shape = shape,
        ),
        shape = shape,
        color = if (selected && solidSelected) accent else Color.Transparent,
        contentColor = if (selected && solidSelected) {
            MaterialTheme.colorScheme.onPrimary
        } else {
            MaterialTheme.colorScheme.onSurface
        },
        border = if (selected && solidSelected) {
            null
        } else {
            BorderStroke(
                width = SkydownUiTokens.elevationHairline,
                color = if (selected) {
                    accent.copy(alpha = 0.42f)
                } else {
                    MaterialTheme.colorScheme.outline.copy(alpha = 0.22f)
                },
            )
        },
    ) {
        content()
    }
}
