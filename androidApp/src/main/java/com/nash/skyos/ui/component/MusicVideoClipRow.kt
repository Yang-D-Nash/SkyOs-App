package com.nash.skyos.ui.component

import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.PlayCircle
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil3.compose.AsyncImage
import com.nash.skyos.R

/** Paired with Swift MusicVideoClipTokens; sp keeps native text scaling enabled. */
internal object MusicVideoClipTokens {
    const val titleSize = 17f
    const val metadataSize = 13.4f
    const val artworkSize = 56f
    const val playIconSize = 24f
}

/** One in-app action; no provider lookup, listener or player belongs in this leaf. */
@Composable
internal fun MusicVideoClipRow(
    title: String,
    metadata: String?,
    artworkUrl: String?,
    identifier: String,
    onSelect: () -> Unit,
) {
    val scheme = MaterialTheme.colorScheme
    val visibleMetadata = metadata?.trim()?.takeIf { it.isNotEmpty() && !it.equals(title.trim(), ignoreCase = true) }
    val interaction = remember(identifier) { MutableInteractionSource() }
    Row(Modifier.fillMaxWidth().testTag(identifier)
        .skydownPressable(interaction, pressedScale = 0.982f)
        .clickable(interactionSource = interaction, indication = LocalIndication.current,
            role = Role.Button, onClickLabel = stringResource(R.string.video_player_open), onClick = onSelect)
        .padding(vertical = SkydownUiTokens.stackSpacingNano)
        .heightIn(min = MusicVideoClipTokens.artworkSize.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        Box(Modifier.size(MusicVideoClipTokens.artworkSize.dp)
            .clip(RoundedCornerShape(SkydownUiTokens.compactRadius))
            .background(scheme.surfaceContainer), contentAlignment = Alignment.Center) {
            Icon(Icons.Default.PlayCircle, contentDescription = null, tint = scheme.onSurfaceVariant)
            AsyncImage(model = artworkUrl, contentDescription = null,
                contentScale = ContentScale.Crop, modifier = Modifier.fillMaxSize())
        }
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano)) {
            Text(title, style = MaterialTheme.typography.bodyLarge.copy(
                fontSize = MusicVideoClipTokens.titleSize.sp, fontWeight = FontWeight.SemiBold), color = scheme.onSurface)
            visibleMetadata?.let {
                Text(it, style = MaterialTheme.typography.bodySmall.copy(
                    fontSize = MusicVideoClipTokens.metadataSize.sp, fontWeight = FontWeight.Medium),
                    color = scheme.onSurfaceVariant, maxLines = 2)
            }
        }
        Icon(Icons.Default.PlayCircle, contentDescription = null, tint = scheme.primary,
            modifier = Modifier.size(MusicVideoClipTokens.playIconSize.dp))
    }
}
