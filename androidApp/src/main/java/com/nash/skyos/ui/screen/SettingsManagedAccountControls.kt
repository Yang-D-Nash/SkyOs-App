package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.component.SkydownEditorChoiceField
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownPanelAppearance
import com.nash.skyos.ui.model.ManagedAccountEditorInput
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownListTitleTextStyle
import com.nash.skyos.ui.theme.SkydownSectionHeadlineTextStyle
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Supplied selections/values only; permission filtering stays in the account editor. */
@Composable
internal fun SettingsManagedRoleSelection(value: String, choices: List<Pair<String, String>>, enabled: Boolean, onChange: (String) -> Unit) {
    SkydownEditorChoiceField(label = "Rolle", value = value, choices = choices, enabled = enabled, onChange = onChange)
}

@Composable
internal fun SettingsManagedPlanSelection(role: String, value: String, title: (String) -> String, summary: (String) -> String,
    enabled: Boolean, onChange: (String) -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
        Text(stringResource(R.string.settings_managed_account_controls_ai_quota_not_a), style = SkydownSectionHeadlineTextStyle)
        val choices = ManagedAccountEditorInput.planChoices(role)
        val selected = ManagedAccountEditorInput.plan(role, value)
        if (choices.size == 1) Text(title(choices.first()), style = SkydownListTitleTextStyle)
        else SkydownEditorChoiceField(label = "Kontingentmodell", value = selected, choices = choices.map { it to title(it) }, enabled = enabled, onChange = onChange)
        Text(summary(selected), style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}

@Composable
internal fun SettingsManagedLimitFields(text: String, visual: String, agent: String, enabled: Boolean,
    onText: (String) -> Unit, onVisual: (String) -> Unit, onAgent: (String) -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        Text(stringResource(R.string.settings_managed_account_controls_daily_limits_draft), style = SkydownSectionHeadlineTextStyle)
        @Composable fun field(title: String, value: String, onChange: (String) -> Unit) {
            val error = when (ManagedAccountEditorInput.issue(value)) {
                ManagedAccountEditorInput.Issue.Required -> "Bitte ein Tageslimit eingeben."
                ManagedAccountEditorInput.Issue.WholeNumber -> "Nur ganze Zahlen verwenden."
                ManagedAccountEditorInput.Issue.Range -> "Erlaubt sind 1 bis 100.000."
                null -> null
            }
            SkydownPremiumTextField(value, onChange, label = title, singleLine = true, enabled = enabled,
                isError = error != null, supportingText = error, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number), modifier = Modifier.fillMaxWidth())
        }
        field("Bot", text, onText); field("Visuals", visual, onVisual); field("Agent", agent, onAgent)
        Text(stringResource(R.string.settings_managed_account_controls_whole_numbers_from_1),
            style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}

@Composable
internal fun SettingsManagedAccountSummary(savedRole: String, savedPlan: String, draftRole: String, draftPlan: String) {
    SkydownCard(appearance = SkydownPanelAppearance.Quiet, contentPadding = PaddingValues(16.dp)) {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
            Text(stringResource(R.string.settings_managed_account_controls_saved_profile_state), style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
            Text("$savedRole · $savedPlan", style = SkydownListTitleTextStyle)
            Text(stringResource(R.string.settings_managed_account_controls_your_draft), style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
            Text("$draftRole · $draftPlan", style = SkydownListTitleTextStyle)
            Text(stringResource(R.string.settings_managed_account_controls_role_and_quota_are),
                style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
