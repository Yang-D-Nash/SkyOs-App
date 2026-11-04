package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.PagerState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Fullscreen
import androidx.compose.material.icons.filled.Image
import androidx.compose.material3.FilledIconButton
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import coil3.compose.AsyncImage
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle

/** iOS detail hero: 390-high gallery, price/name below media, independent close control. */
@Composable
fun MerchProductHero(name: String, price: String, images: List<String>, pager: PagerState,
    onDismiss: () -> Unit, onFullscreen: () -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(16.dp), modifier = Modifier.padding(horizontal = 16.dp)) {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
            IconButton(onClick = onDismiss, modifier = Modifier.testTag("shop.merch.detail.close")) {
                Icon(Icons.Default.Close, contentDescription = "Schließen")
            }
        }
        Box(Modifier.fillMaxWidth().height(390.dp).clip(RoundedCornerShape(24.dp))
            .background(MaterialTheme.colorScheme.surfaceVariant)) {
            MerchSpatialStage(selection = pager.currentPage)
            HorizontalPager(state = pager, modifier = Modifier.fillMaxSize()) { index ->
                Box(Modifier.fillMaxSize().clickable(onClick = onFullscreen), contentAlignment = Alignment.Center) {
                    Icon(Icons.Default.Image, contentDescription = null, tint = MaterialTheme.colorScheme.onSurfaceVariant)
                    AsyncImage(model = images.getOrNull(index), contentDescription = name,
                        contentScale = ContentScale.Fit, modifier = Modifier.fillMaxSize().padding(start = 18.dp, end = 18.dp, top = 14.dp, bottom = 34.dp))
                }
            }
            Column(Modifier.align(Alignment.BottomEnd).padding(14.dp), horizontalAlignment = Alignment.End) {
                FilledIconButton(onClick = onFullscreen, modifier = Modifier.testTag("shop.merch.fullscreen.open")) {
                    Icon(Icons.Default.Fullscreen, contentDescription = "Bilder im Vollbild")
                }
                if (images.size > 1) Text("${pager.currentPage + 1} / ${images.size}",
                    style = MaterialTheme.typography.labelMedium,
                    modifier = Modifier.background(MaterialTheme.colorScheme.surface, RoundedCornerShape(10.dp)).padding(8.dp))
            }
        }
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
            Text(name, style = SkydownSectionTitleTextStyle, modifier = Modifier.semantics { heading() })
            Text(price, style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.primary)
        }
    }
}
