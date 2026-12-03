package com.nash.skyos.ui.component

import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.Icon
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Tune
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.foundation.rememberScrollState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil3.compose.AsyncImage
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownPrimaryActionTextStyle
import com.skydown.shared.model.MerchandiseItem
import com.skydown.shared.model.hasCuratedMerchCategory
import com.skydown.shared.model.merchCategorySubtitle
import com.skydown.shared.model.merchCategoryTitle

@OptIn(ExperimentalFoundationApi::class)
@Composable
fun MerchandiseCard(
    item: MerchandiseItem,
    onTap: (MerchandiseItem) -> Unit,
    modifier: Modifier = Modifier,
    /** First rows in the shelf read slightly larger for scan rhythm (not a separate flow). */
    shelfHighlight: Boolean = false,
    /** Denser, calmer treatment for later rows (curated rhythm, not a new flow). */
    shelfSettled: Boolean = false,
) {
    val largeText = LocalDensity.current.fontScale >= 1.5f
    val formattedPrice = remember(item.price, item.currency) {
        runCatching {
            java.text.NumberFormat.getCurrencyInstance().apply {
                currency = java.util.Currency.getInstance(item.currency.trim().uppercase(java.util.Locale.ROOT))
            }.format(item.price)
        }.getOrElse {
            val number = java.text.NumberFormat.getNumberInstance().apply {
                minimumFractionDigits = 2
                maximumFractionDigits = 2
            }.format(item.price)
            "${item.currency} $number"
        }
    }
    // 22kydwn retail accents only — never third-party brand colors for catalog source.
    val accentColor = if (item.featured) {
        MaterialTheme.colorScheme.tertiary
    } else {
        MaterialTheme.colorScheme.primary
    }
    val accentContainer = if (item.featured) {
        MaterialTheme.colorScheme.tertiaryContainer
    } else {
        MaterialTheme.colorScheme.primaryContainer
    }
    val displayImageUrls = remember(item.imageUrls, item.customImageOverride) {
        item.customImageOverride.takeIf { it.isNotBlank() }
            ?.let { listOf(it) + item.imageUrls.filterNot { url -> url == it } }
            ?: item.imageUrls
    }
    val safeImageUrls = displayImageUrls.ifEmpty { listOf("") }
    val pagerState = rememberPagerState(pageCount = { safeImageUrls.size })
    val padding = when {
        shelfHighlight -> 16.dp
        shelfSettled -> 8.dp
        else -> 12.dp
    }

    // SKYDOWN Deep: keine Box, kein Rahmen – das Produktfoto ist die Fläche (wie iOS).
    Column(
        modifier = modifier.fillMaxWidth().testTag("shop.merch.row").padding(vertical = padding / 2),
    ) {
        Column(
            modifier = Modifier.fillMaxWidth().clickable { onTap(item) },
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingChrome),
        ) {
            Box(
                modifier = Modifier.fillMaxWidth().aspectRatio(1f / 1.05f)
                    .clip(RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
                    .background(Color.White),
            ) {
                HorizontalPager(state = pagerState, modifier = Modifier.fillMaxSize()) { page ->
                    AsyncImage(
                        model = safeImageUrls.getOrNull(page),
                        contentDescription = item.name,
                        modifier = Modifier.fillMaxSize().padding(20.dp),
                        contentScale = ContentScale.Fit,
                    )
                }
                if (safeImageUrls.size > 1) {
                    Row(
                        modifier = Modifier.align(Alignment.BottomCenter).padding(8.dp)
                            .clip(CircleShape).background(MaterialTheme.colorScheme.surface.copy(alpha = 0.94f)).padding(6.dp),
                        horizontalArrangement = Arrangement.spacedBy(4.dp),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        repeat(safeImageUrls.size) { index ->
                            Box(
                                modifier = Modifier
                                    .size(if (pagerState.currentPage == index) 9.dp else 6.dp)
                                    .clip(CircleShape)
                                    .background(if (pagerState.currentPage == index) accentColor
                                        else MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.45f)),
                            )
                        }
                    }
                }
            }
            Row(
                modifier = Modifier.horizontalScroll(rememberScrollState()),
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
            ) {
                MerchStatePill(
                    text = if (item.available) {
                        stringResource(R.string.merch_badge_drop_live)
                    } else {
                        stringResource(R.string.merch_badge_sold_out)
                    },
                    isAccent = item.available,
                    accentColor = accentColor,
                    accentContainer = accentContainer,
                )
                if (item.hasCuratedMerchCategory) {
                    MerchStatePill(
                        text = item.merchCategoryTitle,
                        isAccent = false,
                        accentColor = accentColor,
                        accentContainer = accentContainer,
                    )
                }
                if (safeImageUrls.size > 1) {
                    MerchStatePill(
                        text = stringResource(R.string.merch_badge_images_count, safeImageUrls.size),
                        isAccent = false,
                        accentColor = accentColor,
                        accentContainer = accentContainer,
                    )
                }
                if (item.customBadge.isNotBlank()) {
                    MerchStatePill(
                        text = item.customBadge,
                        isAccent = false,
                        accentColor = accentColor,
                        accentContainer = accentContainer,
                    )
                }
            }

            Text(
                text = item.name,
                style = MaterialTheme.typography.titleLarge.copy(
                    fontFamily = FontFamily(Font(R.font.sky_bodoni_display_bold, FontWeight.Bold)),
                    fontWeight = FontWeight.Bold,
                    fontSize = 28.sp,
                    lineHeight = 32.sp,
                ),
                color = MaterialTheme.colorScheme.onSurface,
            )
            Text(
                text = formattedPrice,
                style = SkydownPrimaryActionTextStyle,
                fontWeight = FontWeight.SemiBold,
                color = MaterialTheme.colorScheme.primary,
            )

            if (item.description.isNotBlank()) {
                Text(
                    text = item.description,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    maxLines = if (largeText) Int.MAX_VALUE else 2,
                    overflow = TextOverflow.Ellipsis,
                )
            }

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(
                    text = if (item.hasCuratedMerchCategory) {
                        item.merchCategorySubtitle
                    } else {
                        stringResource(R.string.merch_house_line)
                    },
                    style = MaterialTheme.typography.labelMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    maxLines = if (largeText) Int.MAX_VALUE else 1,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.weight(1f),
                )
            }
        }
        TextButton(onClick = { onTap(item) }, modifier = Modifier.fillMaxWidth()
            .heightIn(min = SkydownActionTokens.minimumTarget).testTag("shop.product.choose_options")) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                Icon(Icons.Default.Tune, contentDescription = null)
                Text(stringResource(R.string.shop_product_choose_options), style = MaterialTheme.typography.labelLarge)
            }
        }
    }
}

@Composable
private fun MerchStatePill(
    text: String,
    isAccent: Boolean,
    accentColor: Color,
    accentContainer: Color,
) {
    val backgroundColor = if (isAccent) {
        accentContainer.copy(alpha = 0.78f)
    } else {
        MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.76f)
    }
    val contentColor = if (isAccent) {
        accentColor.copy(alpha = 0.98f)
    } else {
        MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f)
    }

    Row(
        modifier = Modifier
            .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
            .background(backgroundColor)
            .padding(horizontal = 10.dp, vertical = 6.dp),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = text,
            style = MaterialTheme.typography.labelMedium,
            color = contentColor,
        )
    }
}
