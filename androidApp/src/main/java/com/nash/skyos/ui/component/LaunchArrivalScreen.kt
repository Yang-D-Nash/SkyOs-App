package com.nash.skyos.ui.component

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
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
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ChevronRight
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.PlayCircle
import androidx.compose.material.icons.filled.ShoppingBag
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedCard
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.graphics.ColorMatrix
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle

/** Interactive arrival matching the iOS hierarchy; no startup fetch or forced media. */
@Composable
fun LaunchArrivalScreen(onOpenHome: () -> Unit, onOpenMusic: () -> Unit,
    onOpenVideography: () -> Unit, onOpenShop: () -> Unit, onReplayIntro: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    val accent = scheme.primary
    val largeText = LocalDensity.current.fontScale >= 1.5f
    // Convert the original black canvas to alpha, as iOS luminanceToAlpha does.
    val logoMask = ColorFilter.colorMatrix(ColorMatrix(floatArrayOf(
        0f,0f,0f,0f,accent.red * 255f,
        0f,0f,0f,0f,accent.green * 255f,
        0f,0f,0f,0f,accent.blue * 255f,
        .2126f,.7152f,.0722f,0f,0f,
    )))
    Box(Modifier.fillMaxSize().background(scheme.background).skydownAtmosphereBackground()
        .safeDrawingPadding().testTag("launch.arrival"), contentAlignment = Alignment.TopCenter) {
        // Bundled owner photograph: no startup download, video decoder or extra listener.
        Box(Modifier.fillMaxWidth().height(360.dp)) {
            Image(painterResource(R.drawable.skydown_street_arrival), contentDescription = null,
                contentScale = ContentScale.Crop, alpha = 0.45f,
                modifier = Modifier.fillMaxSize())
            Box(Modifier.fillMaxSize().background(Brush.verticalGradient(listOf(
                scheme.background.copy(alpha = 0.65f),
                scheme.background.copy(alpha = 0.20f), scheme.background))))
        }
        Column(Modifier.widthIn(max = 620.dp).fillMaxWidth().verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp).padding(top = 16.dp, bottom = 32.dp),
            verticalArrangement = Arrangement.spacedBy(28.dp)) {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Text("22KYDWN / SKYDOWN", modifier = Modifier.weight(1f),
                    style = MaterialTheme.typography.labelSmall, color = scheme.onSurfaceVariant)
                TextButton(onClick = onReplayIntro, modifier = Modifier.heightIn(min = 48.dp).testTag("launch.replay_intro")) {
                    Icon(Icons.Default.PlayCircle, contentDescription = null)
                    Spacer(Modifier.width(6.dp))
                    Text(stringResource(R.string.arrival_intro))
                }
            }
            Column(Modifier.padding(top = if (largeText) 12.dp else SkydownCinemaTokens.arrivalTitleInset.dp), verticalArrangement = Arrangement.spacedBy(16.dp)) {
                Text(stringResource(R.string.arrival_title), style = SkydownSectionTitleTextStyle)
                Text(stringResource(R.string.arrival_body), style = MaterialTheme.typography.bodyLarge, color = scheme.onSurfaceVariant)
            }
            Image(painterResource(R.drawable.skydown_brand_logo), contentDescription = null,
                colorFilter = logoMask, modifier = Modifier.fillMaxWidth().height(
                    (if (largeText) SkydownCinemaTokens.accessibleLogoHeight else SkydownCinemaTokens.arrivalLogoHeight).dp))
            BrandActionButton(stringResource(R.string.arrival_home), onOpenHome, accent,
                modifier = Modifier.fillMaxWidth().testTag("launch.open_home"), icon = Icons.Default.Home)
            Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Text(stringResource(R.string.arrival_explore), style = MaterialTheme.typography.bodyMedium, color = scheme.onSurfaceVariant)
                val titles = listOf(R.string.tabs_music, R.string.tabs_videos, R.string.tabs_merch)
                val details = listOf(R.string.arrival_music_detail, R.string.arrival_video_detail, R.string.arrival_shop_detail)
                val icons = listOf(Icons.Default.MusicNote, Icons.Default.PlayCircle, Icons.Default.ShoppingBag)
                val actions = listOf(onOpenMusic, onOpenVideography, onOpenShop)
                val tags = listOf("music", "video", "merch")
                titles.indices.forEach { index ->
                    OutlinedCard(onClick = actions[index], modifier = Modifier.fillMaxWidth().testTag("launch.open.${tags[index]}")) {
                        Row(Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(14.dp)) {
                            Icon(icons[index], contentDescription = null, tint = accent)
                            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                Text(stringResource(titles[index]), style = MaterialTheme.typography.titleMedium)
                                Text(stringResource(details[index]), style = MaterialTheme.typography.bodyMedium, color = scheme.onSurfaceVariant)
                            }
                            Icon(Icons.Default.ChevronRight, contentDescription = null)
                        }
                    }
                }
            }
        }
    }
}
