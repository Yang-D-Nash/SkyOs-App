package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.model.OwnerReviewRecord
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownSectionHeadlineTextStyle

/** Value-only owner reading surface. No provider links, writes or delivery decisions. */
@Composable
fun OwnerReviewRecordCard(record: OwnerReviewRecord, projectOutbox: Boolean, date: String?, due: String?, attempts: Int?,
    expanded: Boolean, onToggle: () -> Unit) {
    val unknown = stringResource(R.string.owner_review_unknown)
    SkydownCard(Modifier.fillMaxWidth().testTag("${if (projectOutbox) "project.outbox" else "billing.review"}.entry.${record.id}"),
        appearance = SkydownPanelAppearance.Quiet, contentPadding = PaddingValues(16.dp)) {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
            Text(stringResource(R.string.owner_review_read_only), style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
            Text(if (projectOutbox) stringResource(outboxTitle(record.outboxToken))
                else record.text("eventType") ?: stringResource(R.string.owner_review_event_unknown),
                style = SkydownSectionHeadlineTextStyle, modifier = Modifier.semantics { heading() })
            if (!projectOutbox) {
                Text(stringResource(when (record.reasonToken) {
                    "missing" -> R.string.billing_review_reason_missing
                    "blocked" -> R.string.billing_review_reason_blocked
                    "conflict" -> R.string.billing_review_reason_conflict
                    else -> R.string.billing_review_reason_unknown
                }), style = SkydownBodyCaptionTextStyle)
                Text(stringResource(when (record.mode) {
                    true -> R.string.owner_review_mode_live
                    false -> R.string.owner_review_mode_test
                    null -> R.string.billing_review_filter_unknown
                }), style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
                OwnerReviewMetadata(stringResource(R.string.billing_review_field_status), record.text("status") ?: unknown)
            }
            date?.let { Text(it, style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant) }
            if (projectOutbox && attempts != null) Text(stringResource(R.string.project_outbox_attempts, attempts), style = SkydownBodyCaptionTextStyle)
            VideoDisclosureSection(stringResource(R.string.owner_review_details), expanded, onToggle) {
                Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                    OwnerReviewMetadata(stringResource(R.string.owner_review_record_reference), record.id)
                    (if (projectOutbox) OwnerReviewRecord.outboxFields else OwnerReviewRecord.billingFields).forEach { field ->
                        OwnerReviewMetadata(stringResource(when (field) {
                            "status" -> R.string.billing_review_field_status
                            "requestId" -> R.string.project_outbox_reference
                            "providerEventId" -> R.string.billing_review_field_event
                            "customerId" -> R.string.billing_review_field_customer
                            "subscriptionId" -> R.string.billing_review_field_subscription
                            "objectId" -> R.string.billing_review_field_object
                            "expectedUid" -> R.string.billing_review_field_expected
                            else -> R.string.billing_review_field_resolved
                        }), record.text(field) ?: unknown)
                    }
                    if (!projectOutbox) OwnerReviewMetadata(stringResource(R.string.owner_review_raw_reason), record.text("reason") ?: unknown)
                    due?.let { OwnerReviewMetadata(stringResource(R.string.project_outbox_due), it) }
                }
            }
        }
    }
}

@Composable
private fun OwnerReviewMetadata(label: String, value: String) {
    Column(verticalArrangement = Arrangement.spacedBy(3.dp)) {
        Text(label, style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
        SelectionContainer { Text(value, style = SkydownBodyCaptionTextStyle, fontFamily = FontFamily.Monospace) }
    }
}

private fun outboxTitle(token: String): Int = when (token) {
    "queued" -> R.string.project_outbox_queued
    "smtp_missing" -> R.string.project_outbox_smtp_missing
    "sending" -> R.string.project_outbox_sending
    "sent" -> R.string.project_outbox_sent
    "unknown" -> R.string.project_outbox_unknown
    "missing" -> R.string.project_outbox_missing
    else -> R.string.project_outbox_other
}
