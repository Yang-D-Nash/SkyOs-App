package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowOutward
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.PlayCircle
import androidx.compose.material.icons.filled.ShoppingBag
import androidx.compose.material3.Icon
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.skydownIsDarkPalette

/** Interactive arrival matching the iOS hierarchy; no startup fetch or forced media. */
@Composable
fun LaunchArrivalScreen(onOpenHome: () -> Unit, onOpenMusic: () -> Unit,
    onOpenVideography: () -> Unit, onOpenShop: () -> Unit, onReplayIntro: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    Box(Modifier.fillMaxSize().background(scheme.background).skydownAtmosphereBackground()
        .safeDrawingPadding().testTag("launch.arrival"), contentAlignment = Alignment.TopCenter) {

        Column(Modifier.widthIn(max = 620.dp).fillMaxWidth().verticalScroll(rememberScrollState())
            .padding(horizontal = SkydownUiTokens.screenHorizontalPadding)
            .padding(top = SkydownUiTokens.screenTopPadding, bottom = 32.dp),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.screenSectionSpacing)) {
            ArrivalHeader(onReplayIntro)
            SkydownOpeningStage(title = stringResource(R.string.home_hero_business_subtitle),
                message = stringResource(R.string.arrival_body))
            BrandActionButton(stringResource(R.string.arrival_home), onOpenHome, scheme.onSurface,
                modifier = Modifier.fillMaxWidth().testTag("launch.open_home"), icon = Icons.Default.Home)
            ArrivalDestinations(onOpenMusic, onOpenVideography, onOpenShop)
        }
    }
}

@Composable
private fun ArrivalHeader(onReplayIntro: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    FlowRow(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween,
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
        itemVerticalAlignment = Alignment.CenterVertically) {
        Text("22KYDWN / SKYDOWN", style = MaterialTheme.typography.labelSmall,
            color = scheme.onSurfaceVariant)
        TextButton(onClick = onReplayIntro,
            colors = ButtonDefaults.textButtonColors(contentColor = scheme.onSurfaceVariant),
            modifier = Modifier.heightIn(min = 48.dp)
                .skydownCapsuleSurface(accent = scheme.onSurfaceVariant).testTag("launch.replay_intro")) {
            Icon(Icons.Default.PlayCircle, contentDescription = null)
            Spacer(Modifier.width(SkydownUiTokens.stackSpacingDense))
            Text(stringResource(R.string.arrival_intro))
        }
    }
}

@Composable
private fun ArrivalDestinations(onOpenMusic: () -> Unit, onOpenVideography: () -> Unit, onOpenShop: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        Text(stringResource(R.string.arrival_explore), style = MaterialTheme.typography.bodyMedium,
            color = scheme.onSurfaceVariant)
        BoxWithConstraints(Modifier.fillMaxWidth()) {
            val compact = maxWidth >= 312.dp && LocalDensity.current.fontScale < 1.3f
            val destinations = listOf(
                ArrivalDestination(R.string.tabs_music, R.string.arrival_music_detail,
                    Icons.Default.MusicNote, SkydownAtmosphereWorld.Music, "music", onOpenMusic),
                ArrivalDestination(R.string.tabs_videos, R.string.arrival_video_detail,
                    Icons.Default.PlayCircle, SkydownAtmosphereWorld.Video, "video", onOpenVideography),
                ArrivalDestination(R.string.tabs_merch, R.string.arrival_shop_detail,
                    Icons.Default.ShoppingBag, SkydownAtmosphereWorld.Shop, "merch", onOpenShop),
            )
            if (compact) {
                Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                    destinations.forEach { ArrivalDestinationPortal(it, compact = true, modifier = Modifier.weight(1f)) }
                }
            } else {
                Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                    destinations.forEach { ArrivalDestinationPortal(it, compact = false, modifier = Modifier.fillMaxWidth()) }
                }
            }
        }
    }
}

private data class ArrivalDestination(val title: Int, val detail: Int, val icon: ImageVector,
    val world: SkydownAtmosphereWorld, val tag: String, val open: () -> Unit)

@Composable
private fun ArrivalDestinationPortal(destination: ArrivalDestination, compact: Boolean, modifier: Modifier) {
    val scheme = MaterialTheme.colorScheme
    val interaction = remember { MutableInteractionSource() }
    Surface(onClick = destination.open, color = Color.Transparent,
        contentColor = scheme.onSurface, shape = RoundedCornerShape(SkydownUiTokens.tightRadius),
        interactionSource = interaction,
        modifier = modifier.skydownPressable(interaction).testTag("launch.open.${destination.tag}")) {
        Column(Modifier.padding(vertical = SkydownUiTokens.stackSpacingMicro),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
            if (compact) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically) {
                    Icon(destination.icon, contentDescription = null)
                    Icon(Icons.Default.ArrowOutward, contentDescription = null)
                }
                ArrivalDestinationLabel(destination, Modifier.heightIn(min = SkydownUiTokens.destinationCardMinimumHeight))
            } else {
                Row(Modifier.heightIn(min = SkydownUiTokens.destinationCardMinimumHeight),
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.cardPadding),
                    verticalAlignment = Alignment.CenterVertically) {
                    Icon(destination.icon, contentDescription = null)
                    ArrivalDestinationLabel(destination, Modifier.weight(1f))
                    Icon(Icons.Default.ArrowOutward, contentDescription = null)
                }
            }
            Box(Modifier.fillMaxWidth().height(SkydownUiTokens.elevationHairline).background(
                Brush.horizontalGradient(listOf(destination.world.palette(scheme.skydownIsDarkPalette()).rim, Color.Transparent))))
        }
    }
}

@Composable
private fun ArrivalDestinationLabel(destination: ArrivalDestination, modifier: Modifier = Modifier) {
    Column(modifier, verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano)) {
        Text(stringResource(destination.title), style = MaterialTheme.typography.titleMedium)
        Text(stringResource(destination.detail), style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}
