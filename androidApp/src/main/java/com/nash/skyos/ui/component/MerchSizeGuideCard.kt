package com.nash.skyos.ui.component

import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.skydown.shared.model.MerchSizeGuide

@Composable
fun MerchSizeGuideCard(guide: MerchSizeGuide) {
    if (!guide.isValid) return
    var expanded by rememberSaveable(guide) { mutableStateOf(false) }
    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
        TextButton(onClick = { expanded = !expanded }, modifier = Modifier.fillMaxWidth()) {
            Text(stringResource(if (expanded) R.string.shop_size_guide_hide else R.string.shop_size_guide_show))
        }
        if (expanded) {
            Column(
                modifier = Modifier.horizontalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(14.dp),
            ) {
                Row(horizontalArrangement = Arrangement.spacedBy(16.dp)) {
                    Text("cm", Modifier.width(160.dp), fontWeight = FontWeight.SemiBold)
                    guide.sizes.forEach { Text(it, Modifier.width(64.dp), fontWeight = FontWeight.SemiBold) }
                }
                guide.rows.forEach { row ->
                    Row(horizontalArrangement = Arrangement.spacedBy(16.dp)) {
                        Text(row.label, Modifier.width(160.dp), style = MaterialTheme.typography.bodyLarge)
                        row.values.forEachIndexed { index, value ->
                            Text(value, Modifier.width(64.dp).semantics {
                                contentDescription = "${row.label}, ${guide.sizes[index]}: $value cm"
                            }, style = MaterialTheme.typography.bodyLarge)
                        }
                    }
                }
            }
            Text(guide.note, style = MaterialTheme.typography.bodyMedium)
            Text(stringResource(R.string.shop_size_guide_verified, guide.verifiedOn), style = MaterialTheme.typography.labelMedium)
        }
    }
}
