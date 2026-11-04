package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowOutward
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle

/** Navigation with a short purpose, not a decorative activity or a second tab system. */
@Composable
internal fun HomeDestinationButton(label: Int, detail: Int, icon: ImageVector, compact: Boolean,
    onClick: () -> Unit, modifier: Modifier = Modifier) {
    val scheme = MaterialTheme.colorScheme
    val detailRoom = with(LocalDensity.current) { 36.sp.toDp() }
    val symbol: @Composable () -> Unit = { Icon(icon, null, Modifier.size(20.dp), tint = scheme.primary) }
    val labels: @Composable (Modifier) -> Unit = { labelModifier ->
        Column(labelModifier, verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text(stringResource(label), style = MaterialTheme.typography.labelLarge, color = scheme.onSurface)
            Text(stringResource(detail), style = SkydownBodyCaptionTextStyle, color = scheme.onSurfaceVariant,
                modifier = Modifier.heightIn(min = if (compact) detailRoom else 0.dp))
        }
    }
    TextButton(onClick = onClick, modifier = modifier.heightIn(min = 56.dp),
        contentPadding = PaddingValues(vertical = 10.dp)) {
        Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            if (compact) {
                symbol()
                labels(Modifier.fillMaxWidth())
            } else {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(14.dp)) {
                    symbol()
                    labels(Modifier.weight(1f))
                    Icon(Icons.Default.ArrowOutward, null, tint = scheme.onSurfaceVariant)
                }
            }
            HorizontalDivider(color = scheme.onSurfaceVariant.copy(alpha = 0.18f))
        }
    }
}
