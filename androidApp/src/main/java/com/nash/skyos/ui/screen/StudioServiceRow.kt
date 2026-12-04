package com.nash.skyos.ui.screen

import com.nash.skyos.ui.component.SkydownAnimatedIcon
import androidx.compose.animation.animateContentSize
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.skydownContentSizeRevealSpec

/** Expanding details is not booking or selecting a paid service. Prices remain supplied copy. */
@Composable
internal fun StudioServiceRow(packageItem: NicmaProducerPackage, expanded: Boolean, onToggle: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    val expandedLabel = stringResource(if (expanded) R.string.home_composition_expanded else R.string.home_composition_collapsed)
    val light = scheme.tertiary.copy(alpha = if (expanded) 0.6f else 0.12f)
    Column(Modifier.fillMaxWidth().animateContentSize(skydownContentSizeRevealSpec(200))
        .drawBehind { drawLine(light, Offset.Zero, Offset(0f, size.height), strokeWidth = 2.dp.toPx()) }
        .padding(start = SkydownUiTokens.stackSpacingCompact, top = 8.dp, bottom = 8.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        TextButton(onClick = onToggle, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)
            .semantics { stateDescription = expandedLabel }) {
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense)) {
                Text(packageItem.title, style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.SemiBold, color = scheme.onSurface)
                Text(packageItem.price, style = MaterialTheme.typography.titleSmall,
                    color = if (expanded) scheme.onSurface else scheme.onSurfaceVariant)
            }
            SkydownAnimatedIcon(if (expanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore, null)
        }
        if (expanded) SelectionContainer {
            Text(packageItem.detail, style = MaterialTheme.typography.bodyLarge, color = scheme.onSurfaceVariant)
        }
    }
}
