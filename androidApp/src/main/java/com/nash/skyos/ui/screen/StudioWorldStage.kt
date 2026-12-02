package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.filled.GraphicEq
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.mutableStateOf
import androidx.compose.animation.animateContentSize
import com.nash.skyos.ui.component.skydownContentSizeRevealSpec
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawWithCache
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.component.SkydownCinemaTokens
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.SkydownPhotoArtDirection
import com.nash.skyos.ui.component.SkydownWorldPhoto
import com.nash.skyos.ui.component.SkydownLottieAccent
import com.nash.skyos.ui.component.SkydownLottieCue
import com.nash.skyos.ui.theme.SkydownCinemaEditorialTextStyle
import com.nash.skyos.ui.theme.skydownIsDarkPalette

/** Single unframed studio stage with bounded, static light. No new player, timer or IO owner. */
@Composable
internal fun StudioWorldStage(title: String, tagline: String, biography: String, imageUrl: String?) {
    var showsBiography by remember(biography) { mutableStateOf(false) }
    val scheme = MaterialTheme.colorScheme
    val largeText = LocalDensity.current.fontScale >= 1.5f
    val dark = scheme.skydownIsDarkPalette()
    val hasPhotograph = !imageUrl.isNullOrBlank()
    Box(Modifier.fillMaxWidth().testTag("studio.world.stage").drawWithCache {
        val key = scheme.tertiary
        val light = Brush.radialGradient(listOf(key.copy(alpha = if (dark) 0.18f else 0.08f), Color.Transparent),
            center = Offset(size.width * 0.82f, size.height * 0.18f), radius = (maxOf(size.width, size.height) * 0.9f).coerceAtLeast(1f))
        onDrawBehind {
            drawRect(light)
            drawLine(key.copy(alpha = 0.12f), Offset(size.width * 0.08f, size.height * 0.96f), Offset(size.width * 0.45f, size.height * 0.58f))
            drawLine(key.copy(alpha = 0.12f), Offset(size.width * 0.92f, size.height * 0.96f), Offset(size.width * 0.55f, size.height * 0.58f))
        }
    }) {
        if (hasPhotograph) SkydownWorldPhoto(backgroundImageUrl = imageUrl, modifier = Modifier.fillMaxWidth().height(
            (if (largeText) SkydownCinemaTokens.worldPhotoAccessibleHeight else SkydownCinemaTokens.worldPhotoHeight).dp),
            world = SkydownAtmosphereWorld.Music, artDirection = SkydownPhotoArtDirection.Artist)
        Column(Modifier.fillMaxWidth().animateContentSize(skydownContentSizeRevealSpec(200)).padding(24.dp), verticalArrangement = Arrangement.spacedBy(16.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                SkydownLottieAccent(SkydownLottieCue.Horizon, scheme.tertiary, Modifier.size(width = 44.dp, height = 12.dp))
                Text("NICMA / STUDIO", style = MaterialTheme.typography.labelSmall, color = scheme.onSurfaceVariant)
            }
            Spacer(Modifier.height(if (hasPhotograph) { if (largeText) 36.dp else 88.dp } else 0.dp))
            Text(title, style = SkydownCinemaEditorialTextStyle, modifier = Modifier.semantics { heading() })
            if (tagline.isNotBlank()) Text(tagline, style = MaterialTheme.typography.titleMedium)
            Text(stringResource(R.string.studio_world_credit), style = MaterialTheme.typography.bodySmall, color = scheme.onSurfaceVariant)
            Box(Modifier.fillMaxWidth().height(1.dp).background(
                Brush.horizontalGradient(listOf(scheme.tertiary.copy(alpha = 0.55f), Color.Transparent))))
            if (biography.isNotBlank()) {
                val expandedState = stringResource(if (showsBiography) R.string.home_composition_expanded else R.string.home_composition_collapsed)
                TextButton(onClick = { showsBiography = !showsBiography },
                    modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp).testTag("studio.biography.expand")
                        .semantics { stateDescription = expandedState }) {
                    Text(stringResource(if (showsBiography) R.string.studio_world_about_less else R.string.studio_world_about_more),
                        modifier = Modifier.weight(1f), color = scheme.onSurfaceVariant)
                    Icon(if (showsBiography) Icons.Default.ExpandLess else Icons.Default.ExpandMore, contentDescription = null)
                }
                if (showsBiography) SelectionContainer {
                    Text(biography, style = MaterialTheme.typography.bodyLarge, color = scheme.onSurfaceVariant)
                }
            }
        }
    }
}

@Composable
internal fun StudioCatalogEntry(onClick: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    Surface(onClick = onClick, shape = androidx.compose.foundation.shape.RoundedCornerShape(18.dp),
        color = scheme.surfaceContainer, modifier = Modifier.fillMaxWidth().testTag("music.studio.open")) {
        Row(Modifier.heightIn(min = 48.dp).padding(16.dp), horizontalArrangement = Arrangement.spacedBy(12.dp),
            verticalAlignment = Alignment.CenterVertically) {
            Icon(Icons.Default.GraphicEq, null, Modifier.size(22.dp), tint = scheme.tertiary)
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text(stringResource(R.string.music_hub_studio_title), style = MaterialTheme.typography.labelLarge)
                Text(stringResource(R.string.home_services_studio_title), style = MaterialTheme.typography.bodySmall, color = scheme.onSurfaceVariant)
            }
            Icon(Icons.AutoMirrored.Filled.ArrowForward, null)
        }
    }
}
