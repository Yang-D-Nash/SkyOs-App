package com.nash.skyos.ui.component

import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.PlayCircle
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nash.skyos.R

/** Paired with Swift MusicVideoClipTokens; sp keeps native text scaling enabled. */
internal object MusicVideoClipTokens {
    const val titleSize = 17f
    const val metadataSize = 13.4f
    const val artworkWidth = 96f
    const val artworkHeight = 54f
    const val compactBreakpoint = 300f
    const val playIconSize = 24f
}

/** One in-app action; no provider lookup, listener or player belongs in this leaf. */
@Composable
internal fun MusicVideoClipRow(
    title: String,
    metadata: String?,
    artworkUrl: String?,
    identifier: String,
    isSelected: Boolean = false,
    onSelect: () -> Unit,
) {
    val scheme = MaterialTheme.colorScheme
    val visibleMetadata = metadata?.trim()?.takeIf { it.isNotEmpty() && !it.equals(title.trim(), ignoreCase = true) }
    val interaction = remember(identifier) { MutableInteractionSource() }
    BoxWithConstraints(Modifier.fillMaxWidth().testTag(identifier).semantics(mergeDescendants = true) { selected = isSelected }
        .skydownPressable(interaction, pressedScale = 0.982f)
        .clickable(interactionSource = interaction, indication = LocalIndication.current,
            role = Role.Button, onClickLabel = stringResource(R.string.video_player_open), onClick = onSelect)
        .padding(vertical = SkydownUiTokens.stackSpacingNano)
        .heightIn(min = MusicVideoClipTokens.artworkHeight.dp)) {
        val stacked = maxWidth < MusicVideoClipTokens.compactBreakpoint.dp || LocalDensity.current.fontScale >= 1.3f
        val copy: @Composable (Modifier) -> Unit = { copyModifier ->
            Row(copyModifier, verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano)) {
                    Text(title, style = MaterialTheme.typography.bodyLarge.copy(
                        fontSize = MusicVideoClipTokens.titleSize.sp, fontWeight = FontWeight.SemiBold), color = scheme.onSurface)
                    visibleMetadata?.let {
                        Text(it, style = MaterialTheme.typography.bodySmall.copy(
                            fontSize = MusicVideoClipTokens.metadataSize.sp, fontWeight = FontWeight.Medium), color = scheme.onSurfaceVariant)
                    }
                    if (isSelected) Row(Modifier.clearAndSetSemantics {}, verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                        Icon(Icons.Default.Check, contentDescription = null, modifier = Modifier.size(14.dp), tint = scheme.primary)
                        Text(stringResource(R.string.video_selection_selected),
                            style = com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle, color = scheme.primary)
                    }
                }
                Icon(Icons.Default.PlayCircle, contentDescription = null, tint = scheme.primary,
                    modifier = Modifier.size(MusicVideoClipTokens.playIconSize.dp))
            }
        }
        if (stacked) Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
            MusicVideoThumbnail(artworkUrl)
            copy(Modifier.fillMaxWidth())
        } else Row(verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
            MusicVideoThumbnail(artworkUrl)
            copy(Modifier.weight(1f))
        }
    }
}
