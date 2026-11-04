package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ShoppingBag
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import com.nash.skyos.R

/** A missing selection remains understandable; an opening snapshot never supplies a fallback price. */
@Composable
fun MerchProductUnavailableDialog(onClose: () -> Unit) {
    Dialog(onDismissRequest = onClose) {
        Box(Modifier.fillMaxWidth().verticalScroll(rememberScrollState()).padding(12.dp)
            .testTag("shop.detail.catalog_changed")) {
            SkydownPremiumStatePanel(
                title = stringResource(R.string.shop_detail_catalog_changed_title),
                body = stringResource(R.string.shop_detail_catalog_changed_body),
                icon = Icons.Default.ShoppingBag,
                actionLabel = stringResource(R.string.shop_detail_catalog_changed_back),
                onAction = onClose,
            )
        }
    }
}
