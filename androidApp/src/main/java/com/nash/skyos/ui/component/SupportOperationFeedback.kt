package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable

/** Existing request state only: never implies an online human or automatically repeats an action. */
@Composable
fun SupportOperationFeedback(busy: Boolean, error: String?) {
    if (busy) SkydownPremiumStatePanel(title = "Bitte kurz warten",
        body = "Deine Anfrage wird verarbeitet. Eine sofortige Antwort oder Live-Verbindung ist nicht zugesagt.", loading = true)
    else if (error != null) SkydownPremiumStatePanel(title = "Aktion nicht bestätigt",
        body = error + "\n\nPrüfe zuerst Übersicht oder Verlauf. Eine fehlende Bestätigung heißt nicht, dass nichts ausgeführt wurde.",
        tone = SkydownFeedbackTone.Error)
}
