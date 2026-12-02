package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.model.OwnerNetReview
import java.math.BigDecimal
import java.text.DateFormat
import java.text.NumberFormat
import java.util.Currency
import java.util.Date

@Composable fun OwnerNetReviewDetails(review: OwnerNetReview) {
    var expanded by remember(review.reportKey) { mutableStateOf(false) }
    SkydownCard(Modifier.fillMaxWidth(), appearance = SkydownPanelAppearance.Quiet, contentPadding = PaddingValues(16.dp)) {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
            Text(review.reportMonth, style = MaterialTheme.typography.titleMedium)
            Text(stringResource(R.string.owner_net_not_bank), style = MaterialTheme.typography.bodySmall)
            if (review.status == "blocked") SkydownPremiumStatePanel(stringResource(R.string.owner_net_blocked),
                stringResource(when (review.reason) {
                    "source_too_old_or_invalid_date" -> R.string.owner_net_reason_old
                    "net_unavailable" -> R.string.owner_net_reason_net
                    "fiscal_source_already_claimed" -> R.string.owner_net_reason_claimed
                    "policy_missing_or_unreviewed", "ai_policy_missing_or_unreviewed" -> R.string.owner_net_reason_policy
                    else -> R.string.owner_net_reason_review
                }), tone = SkydownFeedbackTone.Warning)
            else {
                if (review.status == "approved") Text(stringResource(R.string.owner_net_already))
                OwnerNetAmount(R.string.owner_net_net, review.reportNetEurMicros)
                OwnerNetAmount(R.string.owner_net_reserve, review.reserveEurMicros)
                OwnerNetAmount(R.string.owner_net_limit, review.limitEurMicros)
                OwnerNetAmount(R.string.owner_net_allocated, review.allocatedEurMicros)
                OwnerNetAmount(R.string.owner_net_remaining, review.remainingEurMicros)
                Text(DateFormat.getDateTimeInstance().format(Date(review.reviewedAtMillis)), style = MaterialTheme.typography.bodySmall)
                review.validUntilMillis?.let {
                    Text(stringResource(R.string.owner_net_new_until)); Text(DateFormat.getDateTimeInstance().format(Date(it)), style = MaterialTheme.typography.bodySmall)
                }
            }
            VideoDisclosureSection(stringResource(R.string.owner_net_details), expanded, { expanded = !expanded }) {
                Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    review.products.forEach { row ->
                        SelectionContainer { Text(row.productId, style = MaterialTheme.typography.bodySmall) }
                        OwnerNetAmount(R.string.owner_net_net, row.netEurMicros); OwnerNetAmount(R.string.owner_net_limit, row.limitEurMicros)
                        OwnerNetAmount(R.string.owner_net_allocated, row.allocatedEurMicros)
                    }
                    SelectionContainer { Text(review.reportKey, style = MaterialTheme.typography.bodySmall) }
                    review.policyRevision?.let { Text(it, style = MaterialTheme.typography.bodySmall) }
                }
            }
        }
    }
}
@Composable private fun OwnerNetAmount(label: Int, value: Long?) {
    Column(verticalArrangement = Arrangement.spacedBy(3.dp)) {
        Text(stringResource(label), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        val amount = value?.let { NumberFormat.getCurrencyInstance().apply {
            currency = Currency.getInstance("EUR"); minimumFractionDigits = 2; maximumFractionDigits = 6
        }.format(BigDecimal.valueOf(it, 6)) } ?: stringResource(R.string.owner_net_unknown)
        SelectionContainer { Text(amount) }
    }
}
