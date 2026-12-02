package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.systemBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownPrimaryActionTextStyle
import com.skydown.shared.model.CartItem

/** Supplied-value review; the feature owner retains its frozen source and submission checks. */
@Composable
fun CartCheckoutReviewDialog(items: List<CartItem>, customer: String, address: String, payment: String,
    total: String, hosted: Boolean, zeroCost: Boolean, isSubmitting: Boolean, requiresReview: Boolean,
    onConfirm: () -> Unit, onDismiss: () -> Unit) {
    val continuesToPayment = hosted && !zeroCost
    Dialog(onDismissRequest = { if (!isSubmitting) onDismiss() },
        properties = DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false)) {
        Column(Modifier.fillMaxSize()
            .skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Shop, includeScreenGradient = false)
            .systemBarsPadding()) {
            Row(Modifier.fillMaxWidth().padding(horizontal = 20.dp),
                verticalAlignment = Alignment.CenterVertically) {
                Text(stringResource(R.string.cart_review_title), style = SkydownPrimaryActionTextStyle, modifier = Modifier.weight(1f))
                IconButton(onClick = onDismiss, enabled = !isSubmitting, modifier = Modifier.size(SkydownActionTokens.minimumTarget)) {
                    Icon(Icons.Default.Close, stringResource(R.string.cart_review_back))
                }
            }
            Column(Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(20.dp)
                .testTag("cart.checkout.review"),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable)) {
                SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Shop)
                Text(stringResource(if (continuesToPayment) R.string.cart_review_hint_hosted else R.string.cart_review_hint_direct),
                    style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
                CartCheckoutReviewItems(items)
                CartCheckoutReviewDetail(stringResource(R.string.cart_review_contact), customer)
                CartCheckoutReviewDetail(stringResource(R.string.cart_review_address), address)
                CartCheckoutReviewDetail(stringResource(R.string.cart_review_payment), payment)
                Text(stringResource(R.string.cart_review_total), style = SkydownBodyCaptionTextStyle)
                Text(total, style = SkydownPrimaryActionTextStyle, color = MaterialTheme.colorScheme.primary)
                Text(stringResource(R.string.cart_review_safety), style = SkydownBodyCaptionTextStyle,
                    color = MaterialTheme.colorScheme.onSurfaceVariant)
                CartReviewSubmissionFeedback(isSubmitting, requiresReview)
                if (!requiresReview) BrandActionButton(stringResource(if (isSubmitting) R.string.cart_review_preparing
                    else if (continuesToPayment) R.string.cart_review_proceed else R.string.cart_review_submit),
                    onConfirm, accent = MaterialTheme.colorScheme.primary, enabled = !isSubmitting, isLoading = isSubmitting,
                    modifier = Modifier.fillMaxWidth().testTag("cart.checkout.review.confirm"))
                BrandActionButton(stringResource(R.string.cart_review_back), onDismiss,
                    accent = MaterialTheme.colorScheme.primary, filled = false, enabled = !isSubmitting,
                    modifier = Modifier.fillMaxWidth().testTag("cart.checkout.review.back"))
            }
        }
    }
}
