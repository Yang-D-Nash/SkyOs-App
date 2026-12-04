package com.nash.skyos.ui.component

import androidx.compose.foundation.LocalIndication
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle
import com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle
import com.nash.skyos.ui.theme.SkydownPrimaryActionTextStyle
import com.nash.skyos.ui.theme.SkydownListTitleTextStyle
import com.nash.skyos.ui.theme.skydownAccentHighlight
import com.nash.skyos.ui.theme.skydownSecondaryText
import com.nash.skyos.ui.theme.skydownText
import com.skydown.shared.model.MerchandiseItem

/** One real garment leads; no new catalog request or purchase authority. */
@Composable
fun ShopLandingCuratedModule(featuredItem: MerchandiseItem?, editorialPicks: List<MerchandiseItem>,
    onOpenItem: (MerchandiseItem) -> Unit) {
    val scheme = MaterialTheme.colorScheme
    val accent = scheme.skydownAccentHighlight()
    val largeType = LocalDensity.current.fontScale >= 1.5f
    val featuredId = featuredItem?.id
    val secondaryPicks = editorialPicks.take(5).filter { featuredId == null || it.id != featuredId }
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingHero)) {
        featuredItem?.let { item ->
            val interaction = remember(item.id) { MutableInteractionSource() }
            Column(Modifier.fillMaxWidth().testTag("shop.collection.featured")
                .skydownPressable(interaction)
                .clickable(interactionSource = interaction, indication = LocalIndication.current,
                    role = Role.Button, onClick = { onOpenItem(item) }),
                verticalArrangement = Arrangement.spacedBy(12.dp)) {
                ShopEditorialArtwork(urlString = item.customImageOverride.takeIf { it.isNotBlank() }
                    ?: item.imageUrls.firstOrNull().orEmpty(), blendsWithWorld = true,
                    modifier = Modifier.fillMaxWidth().height(if (largeType)
                        ShopCollectionSceneTokens.accessibleFeaturedHeight else ShopCollectionSceneTokens.featuredHeight))
                Text(stringResource(R.string.shop_scene_featured),
                    style = SkydownSectionEyebrowTextStyle, color = accent)
                Text(item.name, style = SkydownSectionTitleTextStyle, color = scheme.skydownText())
                if (item.price.isFinite() && item.price > 0) Text(
                    remember(item.price, item.currency) {
                        runCatching { java.text.NumberFormat.getCurrencyInstance().apply {
                            currency = java.util.Currency.getInstance(item.currency)
                        }.format(item.price) }.getOrElse { "${item.currency} ${item.price}" }
                    }, style = SkydownPrimaryActionTextStyle, color = scheme.skydownSecondaryText())
                Row(Modifier.fillMaxWidth().heightIn(min = SkydownActionTokens.minimumTarget)) {
                    Text(stringResource(R.string.shop_scene_open), style = SkydownPrimaryActionTextStyle, color = accent)
                    Spacer(Modifier.weight(1f))
                    Icon(Icons.AutoMirrored.Filled.ArrowForward, null, tint = accent)
                }
            }
        }
        if (secondaryPicks.isNotEmpty()) {
            LazyRow(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                items(secondaryPicks) { item ->
                    val interaction = remember(item.id) { MutableInteractionSource() }
                    Column(Modifier.width(if (largeType)
                        ShopCollectionSceneTokens.accessibleShelfWidth else ShopCollectionSceneTokens.shelfWidth)
                        .skydownPressable(interaction)
                        .clickable(interactionSource = interaction, indication = LocalIndication.current,
                            role = Role.Button, onClick = { onOpenItem(item) }),
                        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano)) {
                        ShopEditorialArtwork(urlString = item.customImageOverride.takeIf { it.isNotBlank() }
                            ?: item.imageUrls.firstOrNull().orEmpty(),
                            modifier = Modifier.fillMaxWidth().aspectRatio(1f))
                        Text(item.name, style = SkydownListTitleTextStyle, color = scheme.skydownText())
                    }
                }
            }
        }
    }
}
