package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.outlined.RadioButtonUnchecked
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.model.FulfillmentJourneyPresentation
import com.nash.skyos.ui.theme.SkydownSectionHeadlineTextStyle
import com.nash.skyos.ui.theme.SkydownListTitleTextStyle
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle

@Composable
fun FulfillmentEditorSection(title: String, content: @Composable ColumnScope.() -> Unit) {
    SkydownCard(modifier = Modifier.fillMaxWidth(), appearance = SkydownPanelAppearance.Quiet,
        contentPadding = PaddingValues(16.dp)) {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
            Text(title, style = SkydownSectionHeadlineTextStyle, modifier = Modifier.semantics { heading() })
            content()
        }
    }
}

/** Supplied facts and draft only. The steps are not selectable shortcuts. */
@Composable
fun FulfillmentJourneyCard(presentation: FulfillmentJourneyPresentation) {
    val scheme = MaterialTheme.colorScheme
    FulfillmentEditorSection(stringResource(R.string.fulfillment_journey_title)) {
        FulfillmentJourneyPresentation.stages.forEach { stage ->
            val cue = presentation.cue(stage)
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp), modifier = Modifier.semantics(mergeDescendants = true) {}) {
                Icon(when (cue) {
                    FulfillmentJourneyPresentation.Cue.Saved -> Icons.Default.CheckCircle
                    FulfillmentJourneyPresentation.Cue.Draft -> Icons.Default.Edit
                    FulfillmentJourneyPresentation.Cue.Neutral -> Icons.Outlined.RadioButtonUnchecked
                }, contentDescription = null, tint = if (cue == FulfillmentJourneyPresentation.Cue.Neutral) scheme.onSurfaceVariant else scheme.primary)
                Column {
                    Text(stringResource(when (stage) {
                        "preparing" -> R.string.fulfillment_journey_preparing
                        "ordered" -> R.string.fulfillment_journey_ordered
                        "shipped" -> R.string.fulfillment_journey_shipped
                        else -> R.string.fulfillment_journey_completed
                    }), style = SkydownListTitleTextStyle)
                    if (cue != FulfillmentJourneyPresentation.Cue.Neutral) Text(stringResource(
                        if (cue == FulfillmentJourneyPresentation.Cue.Saved) R.string.fulfillment_journey_saved else R.string.fulfillment_journey_draft
                    ), style = SkydownBodyCaptionTextStyle, color = scheme.onSurfaceVariant)
                }
            }
        }
        Text(stringResource(when (presentation.guidance) {
            "preparing" -> R.string.fulfillment_journey_hint_preparing
            "ordered" -> R.string.fulfillment_journey_hint_ordered
            "shipped" -> R.string.fulfillment_journey_hint_shipped
            "completed" -> R.string.fulfillment_journey_hint_completed
            "unknown" -> R.string.fulfillment_journey_hint_unknown
            else -> R.string.fulfillment_journey_hint_unavailable
        }), style = SkydownBodyCaptionTextStyle, color = scheme.onSurfaceVariant)
    }
}
