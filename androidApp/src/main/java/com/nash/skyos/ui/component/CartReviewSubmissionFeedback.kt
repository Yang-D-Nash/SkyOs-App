package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownListTitleTextStyle

/** Pending/unknown only. No progress percentages, retry or payment-success claim. */
@Composable
internal fun CartReviewSubmissionFeedback(isSubmitting: Boolean, requiresReview: Boolean) {
    if (isSubmitting || requiresReview) Row(
        Modifier.testTag("cart.checkout.review.status").semantics { liveRegion = LiveRegionMode.Polite },
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        SkydownLottieAccent(if (isSubmitting) SkydownLottieCue.Pending else SkydownLottieCue.Attention,
            MaterialTheme.colorScheme.primary, Modifier.size(20.dp), active = isSubmitting)
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
            Text(stringResource(if (isSubmitting) R.string.cart_review_preparing else R.string.cart_review_status_check),
                style = SkydownListTitleTextStyle)
            Text(stringResource(if (isSubmitting) R.string.cart_review_pending_detail else R.string.cart_review_incomplete_detail),
                style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
