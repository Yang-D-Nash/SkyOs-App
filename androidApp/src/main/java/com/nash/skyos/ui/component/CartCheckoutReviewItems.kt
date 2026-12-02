package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownListTitleTextStyle
import com.nash.skyos.ui.theme.SkydownPrimaryActionTextStyle
import com.nash.skyos.ui.theme.SkydownSectionHeadlineTextStyle
import com.skydown.shared.model.CartItem
import java.text.NumberFormat
import java.util.Currency

/** Explicit three-line windows. Presentation never changes the reviewed source or starts IO. */
@Composable
internal fun CartCheckoutReviewItems(items: List<CartItem>) {
    val identity = items.map { listOf(it.item.id, it.catalogVariantId, it.size, it.color) }
    var page by remember(identity) { mutableIntStateOf(0) }
    val pageSize = 3
    val pageCount = ((items.size + pageSize - 1) / pageSize).coerceAtLeast(1)
    val currentPage = page.coerceIn(0, pageCount - 1)
    val summaryItems = items.drop(currentPage * pageSize).take(pageSize)
    SkydownCard(appearance = SkydownPanelAppearance.Quiet,
        modifier = Modifier.fillMaxWidth().testTag("cart.checkout.review.items")) {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed)) {
            Text(stringResource(R.string.cart_review_selection), style = SkydownSectionHeadlineTextStyle,
                modifier = Modifier.semantics { heading() })
            Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                Text(stringResource(R.string.cart_review_counts, items.size, items.sumOf { it.quantity }),
                    style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
                summaryItems.forEach { line ->
                    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                        Text(line.item.name, style = SkydownListTitleTextStyle)
                        Text(stringResource(R.string.cart_review_variant, line.quantity, line.size)
                            + line.color?.trim()?.takeIf(String::isNotEmpty)?.let { " · $it" }.orEmpty(),
                            style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
                        val amount = remember(line.unitPrice, line.item.price, line.quantity) {
                            NumberFormat.getCurrencyInstance().apply { currency = Currency.getInstance("EUR") }
                                .format((line.unitPrice ?: line.item.price) * line.quantity)
                        }
                        Text(amount, style = SkydownPrimaryActionTextStyle, color = MaterialTheme.colorScheme.primary)
                    }
                    HorizontalDivider()
                }
                if (pageCount > 1) SkydownPageControls(page, pageCount, onPageChange = { page = it })
            }
        }
    }
}

@Composable
internal fun CartCheckoutReviewDetail(title: String, value: String) {
    SkydownCard(appearance = SkydownPanelAppearance.Quiet, modifier = Modifier.fillMaxWidth()) {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed)) {
            Text(title, style = SkydownSectionHeadlineTextStyle, modifier = Modifier.semantics { heading() })
            SelectionContainer { Text(value, style = MaterialTheme.typography.bodyLarge) }
        }
    }
}
