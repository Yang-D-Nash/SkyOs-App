package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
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
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Fullscreen
import androidx.compose.material.icons.filled.Image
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
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalWindowInfo
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import coil3.compose.AsyncImage
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownCinemaEditorialTextStyle
import com.nash.skyos.ui.theme.SkydownPrimaryActionTextStyle
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle

/** Responsive fitted garment gallery. Values/callbacks only, no purchase authority. */
@Composable
fun MerchProductHero(name: String, price: String, images: List<String>, pager: PagerState,
    onDismiss: () -> Unit, onFullscreen: () -> Unit, priceKnown: Boolean) {
    val density = LocalDensity.current
    val compactHeight = LocalWindowInfo.current.containerSize.height / density.density < 480
    Column(verticalArrangement = Arrangement.spacedBy(16.dp), modifier = Modifier.padding(horizontal = 20.dp)) {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
            IconButton(onClick = onDismiss, modifier = Modifier.testTag("shop.merch.detail.close")) {
                Icon(Icons.Default.Close, contentDescription = stringResource(R.string.common_close))
            }
        }
        BoxWithConstraints(Modifier.fillMaxWidth()) {
            val galleryHeight = if (density.fontScale >= 1.5f || compactHeight) ShopCollectionSceneTokens.galleryMinimumHeight
                else (maxWidth * ShopCollectionSceneTokens.galleryWidthScale).coerceIn(
                    ShopCollectionSceneTokens.galleryMinimumHeight, ShopCollectionSceneTokens.galleryMaximumHeight)
            Box(Modifier.fillMaxWidth().height(galleryHeight).skydownHeroSource(SkydownHeroSourceId.merchGallery).clip(RoundedCornerShape(24.dp))
                // SKYDOWN Deep: Bühne ohne Haarlinie (wie iOS).
                .background(MaterialTheme.colorScheme.surfaceVariant)) {
                MerchSpatialStage(selection = pager.currentPage)
                HorizontalPager(state = pager, modifier = Modifier.fillMaxSize()) { index ->
                    Box(Modifier.fillMaxSize().clickable(onClick = onFullscreen), contentAlignment = Alignment.Center) {
                        Icon(Icons.Default.Image, contentDescription = null, tint = MaterialTheme.colorScheme.onSurfaceVariant)
                        AsyncImage(model = images.getOrNull(index), contentDescription = name,
                            contentScale = ContentScale.Fit, modifier = Modifier.fillMaxSize().padding(start = 18.dp, end = 18.dp, top = 14.dp, bottom = 34.dp)
                                .clip(RoundedCornerShape(SkydownUiTokens.cardCornerRadius)))
                    }
                }
                Column(Modifier.align(Alignment.BottomEnd).padding(14.dp), horizontalAlignment = Alignment.End) {
                    IconButton(onClick = onFullscreen, modifier = Modifier.size(SkydownActionTokens.minimumTarget)
                        .background(MaterialTheme.colorScheme.surface, CircleShape).testTag("shop.merch.fullscreen.open")) {
                        Icon(Icons.Default.Fullscreen, contentDescription = stringResource(R.string.shop_image_inspect))
                    }
                    if (images.size > 1) Text("${pager.currentPage + 1} / ${images.size}",
                        style = SkydownBodyCaptionTextStyle,
                        modifier = Modifier.background(MaterialTheme.colorScheme.surface, CircleShape).padding(8.dp))
                }
            }
        }
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
            // Geschützter Bindestrich: „Full-Zip“ bricht nicht als „Full- / Zip“ um (wie iOS).
            Text(name.replace('-', '\u2011'), style = SkydownCinemaEditorialTextStyle, modifier = Modifier.semantics { heading() })
            Text(price, style = if (priceKnown) SkydownPrimaryActionTextStyle else SkydownBodyCaptionTextStyle,
                color = if (priceKnown) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
