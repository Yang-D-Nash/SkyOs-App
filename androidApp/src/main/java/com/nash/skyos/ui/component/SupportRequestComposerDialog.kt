package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowUpward
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.layout.heightIn
import androidx.compose.ui.Alignment
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.nash.skyos.model.chat.ChatDraftEligibility
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Stateless draft editing. The parent owns request IDs and confirmed success. */
@Composable
fun SupportRequestComposerDialog(title: String, details: String, wantsLive: Boolean, busy: Boolean, error: String?,
    onTitle: (String) -> Unit, onDetails: (String) -> Unit, onLive: (Boolean) -> Unit, onSend: () -> Unit, onClose: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    val focus = LocalFocusManager.current
    val keyboard = LocalSoftwareKeyboardController.current
    val valid = ChatDraftEligibility.support(title, details, busy)
    val titleIssue = if (title.length > 120) stringResource(R.string.support_experience_subject_limit) else null
    val detailsIssue = if (details.length > 2000) stringResource(R.string.support_experience_details_limit) else null
    val completionHint = when {
        title.isBlank() -> stringResource(R.string.support_experience_subject_required)
        titleIssue != null -> titleIssue
        details.isBlank() -> stringResource(R.string.support_experience_details_required)
        else -> detailsIssue ?: stringResource(R.string.support_experience_review)
    }
    val close = { focus.clearFocus(force = true); keyboard?.hide(); onClose() }
    Dialog(onDismissRequest = { if (!busy) close() }, properties = DialogProperties(usePlatformDefaultWidth = false,
        decorFitsSystemWindows = false, dismissOnBackPress = !busy)) {
        Surface(color = Color.Transparent, modifier = Modifier.fillMaxSize()) {
            Column(Modifier.fillMaxSize().skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Connection)
                .safeDrawingPadding().imePadding().verticalScroll(rememberScrollState()).padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                TextButton(onClick = close, enabled = !busy) { Text(stringResource(R.string.auth_close)) }
                SkydownWorldSectionHeader(section = stringResource(R.string.support_app_support_request_sheet_support), title = stringResource(R.string.chat_support_request_draft_form_request_support),
                    message = stringResource(R.string.support_experience_intro),
                    world = SkydownAtmosphereWorld.Connection, role = SkydownWorldHeaderRole.Workspace) {}
                SkydownPremiumTextField(value = title, onValueChange = onTitle, label = stringResource(R.string.support_experience_subject), enabled = !busy,
                    placeholderContent = { Text(stringResource(R.string.support_experience_subject_placeholder)) },
                    isError = titleIssue != null, supportingText = titleIssue, modifier = Modifier.fillMaxWidth())
                Text("${title.length} / 120", color = if (title.length > 120) scheme.error else scheme.onSurfaceVariant, style = MaterialTheme.typography.bodySmall)
                SkydownPremiumTextField(value = details, onValueChange = onDetails, label = stringResource(R.string.support_experience_details), enabled = !busy,
                    placeholderContent = { Text(stringResource(R.string.support_experience_details_placeholder)) },
                    isError = detailsIssue != null, supportingText = detailsIssue,
                    singleLine = false, minLines = 4, maxLines = 10, modifier = Modifier.fillMaxWidth())
                Text("${details.length} / 2000", color = if (details.length > 2000) scheme.error else scheme.onSurfaceVariant, style = MaterialTheme.typography.bodySmall)
                Row(Modifier.fillMaxWidth().heightIn(min = 48.dp)
                    .toggleable(value = wantsLive, enabled = !busy, role = Role.Switch, onValueChange = onLive),
                    verticalAlignment = Alignment.CenterVertically) {
                    Text(stringResource(R.string.support_request_composer_dialog_request_live_support), Modifier.weight(1f))
                    Switch(wantsLive, onCheckedChange = null, enabled = !busy, modifier = Modifier.clearAndSetSemantics {})
                }
                Text(stringResource(R.string.support_request_composer_dialog_the_request_is_waiting), style = MaterialTheme.typography.bodySmall)
                SupportOperationFeedback(busy, error, busyTitle = stringResource(R.string.support_experience_processing),
                    busyMessage = stringResource(R.string.support_experience_wait), failureTitle = stringResource(R.string.support_experience_unconfirmed),
                    recoveryMessage = stringResource(R.string.support_experience_recovery))
                if (!busy) Text(completionHint, style = MaterialTheme.typography.bodySmall, color = scheme.onSurfaceVariant)
                BrandActionButton(stringResource(R.string.support_experience_send), { focus.clearFocus(force = true); keyboard?.hide(); onSend() },
                    scheme.primary, icon = Icons.Default.ArrowUpward, enabled = valid, isLoading = busy, modifier = Modifier.fillMaxWidth())
                Text(stringResource(R.string.support_request_composer_dialog_when_you_close_your),
                    style = MaterialTheme.typography.bodySmall, color = scheme.onSurfaceVariant)
            }
        }
    }
}
