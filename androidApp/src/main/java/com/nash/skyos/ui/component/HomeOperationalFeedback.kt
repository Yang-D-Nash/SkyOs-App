package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Read-only UI bindings; never refreshes data or requests a briefing on its own. */
@Composable
fun HomeSyncFeedback(syncPaused: Boolean, onRetry: () -> Unit) {
    SkydownPremiumStatePanel(
        title = stringResource(R.string.home_ui_sync_title),
        body = stringResource(if (syncPaused) R.string.home_recovery_sync_paused else R.string.home_ui_sync_body),
        actionLabel = stringResource(R.string.common_retry), onAction = onRetry,
        tone = SkydownFeedbackTone.Warning,
    )
}

@Composable
fun HomeBriefingFeedback(loading: Boolean, message: String?, failed: Boolean) {
    if (loading) {
        SkydownPremiumStatePanel(title = "Briefing wird vorbereitet",
            body = "Noch ist kein neuer Bericht bestätigt. Bitte nicht doppelt anfordern.", loading = true)
    } else if (!message.isNullOrBlank()) {
        SkydownPremiumStatePanel(title = if (failed) "Briefing nicht bestätigt" else "Briefing-Hinweis",
            body = message + "\n\nEin Bericht ist eine Momentaufnahme. Prüfe Datum und Datenstatus vor dem Teilen.",
            tone = if (failed) SkydownFeedbackTone.Error else SkydownFeedbackTone.Neutral)
    }
}
