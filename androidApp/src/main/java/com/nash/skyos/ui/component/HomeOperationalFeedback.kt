package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable

/** Read-only UI bindings; never refreshes data or requests a briefing on its own. */
@Composable
fun HomeSyncFeedback(message: String, onRetry: () -> Unit) {
    SkydownPremiumStatePanel(
        title = "Überblick nicht aktuell",
        body = message + "\n\nDie Übersicht kann unvollständig sein. Prüfe die Verbindung und lade bewusst erneut.",
        actionLabel = "Erneut laden", onAction = onRetry,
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
