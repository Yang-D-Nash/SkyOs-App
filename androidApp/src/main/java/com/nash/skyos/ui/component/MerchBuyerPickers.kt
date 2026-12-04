package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.key
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.unit.dp
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Same selection order and explicit size choice as iOS MerchBuyerSelection. */
@Composable
fun MerchBuyerPickers(colors: List<String>, sizes: List<String>, color: String, size: String,
    onColorChange: (String) -> Unit, onSizeChange: (String) -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        if (colors.isNotEmpty()) {
            MerchChoice(stringResource(R.string.shop_selection_color), color, colors, onColorChange, "shop.detail.color_picker")
            if (colors.size == 1) Text(stringResource(R.string.shop_selection_one_color), style = MaterialTheme.typography.bodySmall)
        }
        if (sizes.isEmpty()) Text(stringResource(R.string.shop_selection_no_sizes),
            style = MaterialTheme.typography.bodySmall)
        else MerchChoice(stringResource(R.string.shop_selection_size), size, sizes, onSizeChange, "shop.detail.size_picker")
    }
}

@Composable
private fun MerchChoice(title: String, value: String, options: List<String>,
    onChange: (String) -> Unit, tag: String) {
    // „Größe: M“ – ohne Wahl nur „Größe“; die Kaufleiste nennt den offenen Schritt (wie iOS).
    val minimumWidth = if ((options.maxOfOrNull { it.length } ?: 0) > MerchBuyerChoiceTokens.wideOptionCharacters)
        MerchBuyerChoiceTokens.wideMinimumWidth else MerchBuyerChoiceTokens.minimumWidth
    Column(Modifier.fillMaxWidth().testTag(tag), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Text(if (value.isBlank()) title else "$title: $value", style = MaterialTheme.typography.labelLarge)
        val largeText = LocalDensity.current.fontScale >= 1.5f
        BoxWithConstraints(Modifier.fillMaxWidth()) {
            val columns = if (largeText || !constraints.hasBoundedWidth) 1 else ((maxWidth + MerchBuyerChoiceTokens.gap.dp) /
                (minimumWidth + MerchBuyerChoiceTokens.gap).dp).toInt().coerceAtLeast(1)
            Column(verticalArrangement = Arrangement.spacedBy(MerchBuyerChoiceTokens.gap.dp)) {
                options.chunked(columns).forEach { choices ->
                    Row(horizontalArrangement = Arrangement.spacedBy(MerchBuyerChoiceTokens.gap.dp)) {
                        choices.forEach { option -> key(option) {
                            MerchBuyerChoiceButton(title, option, option == value, Modifier.weight(1f)) { onChange(option) }
                        } }
                        repeat(columns - choices.size) { Spacer(Modifier.weight(1f)) }
                    }
                }
            }
        }
    }
}
