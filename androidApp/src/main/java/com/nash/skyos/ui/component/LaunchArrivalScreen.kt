package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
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
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/** Interactive arrival matching the iOS hierarchy; no startup fetch or forced media. */
@Composable
fun LaunchArrivalScreen(onOpenHome: () -> Unit, onOpenMusic: () -> Unit,
    onOpenVideography: () -> Unit, onOpenShop: () -> Unit, onReplayIntro: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    val accent = scheme.onSurface
    Box(Modifier.fillMaxSize().background(scheme.background).skydownAtmosphereBackground()
        .safeDrawingPadding().testTag("launch.arrival"), contentAlignment = Alignment.TopCenter) {

        Column(Modifier.widthIn(max = 620.dp).fillMaxWidth().verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp).padding(top = 16.dp, bottom = 32.dp),
            verticalArrangement = Arrangement.spacedBy(28.dp)) {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Text("22KYDWN / SKYDOWN", modifier = Modifier.weight(1f),
                    style = MaterialTheme.typography.labelSmall, color = scheme.onSurfaceVariant)
                TextButton(onClick = onReplayIntro, colors = ButtonDefaults.textButtonColors(contentColor = accent),
                    modifier = Modifier.heightIn(min = 48.dp).testTag("launch.replay_intro")) {
                    Icon(Icons.Default.PlayCircle, contentDescription = null)
                    Spacer(Modifier.width(6.dp))
                    Text(stringResource(R.string.arrival_intro))
                }
            }
            SkydownOpeningStage(title = stringResource(R.string.home_hero_business_subtitle),
                message = stringResource(R.string.arrival_body))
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
                    Surface(onClick = actions[index], color = androidx.compose.ui.graphics.Color.Transparent,
                        modifier = Modifier.fillMaxWidth().testTag("launch.open.${tags[index]}")) {
                        Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                            Row(Modifier.heightIn(min = 48.dp), verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(16.dp)) {
                                Icon(icons[index], contentDescription = null, tint = accent)
                                Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                    Text(stringResource(titles[index]), style = MaterialTheme.typography.titleMedium)
                                    Text(stringResource(details[index]), style = MaterialTheme.typography.bodyMedium, color = scheme.onSurfaceVariant)
                                }
                                Icon(Icons.Default.ArrowOutward, contentDescription = null)
                            }
                            HorizontalDivider()
                        }
                    }
                }
            }
        }
    }
}
