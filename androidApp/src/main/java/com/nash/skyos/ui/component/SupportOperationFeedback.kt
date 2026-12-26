package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.MaterialTheme
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/** Existing request state only: never implies an online human or automatically repeats an action. */
@Composable
fun SupportOperationFeedback(busy: Boolean, error: String?, busyTitle: String = "Bitte kurz warten",
    busyMessage: String = "Deine Anfrage wird verarbeitet. Eine sofortige Antwort oder Live-Verbindung ist nicht zugesagt.",
    failureTitle: String = stringResource(R.string.support_experience_check_operation),
    recoveryMessage: String = "Prüfe zuerst Übersicht oder Verlauf. Eine fehlende Bestätigung heißt nicht, dass nichts ausgeführt wurde.") {
    if (!busy && error == null) return
    SelectionContainer {
        if (busy) SkydownPremiumStatePanel(title = busyTitle, body = busyMessage, loading = true,
            activityIndicator = { SkydownLottieAccent(SkydownLottieCue.Pending, MaterialTheme.colorScheme.primary,
                Modifier.size(width = 28.dp, height = 20.dp)) })
        else if (error != null) SkydownPremiumStatePanel(title = failureTitle,
            body = error + "\n\n" + recoveryMessage, tone = SkydownFeedbackTone.Error,
            statusIndicator = { SkydownLottieAccent(SkydownLottieCue.Attention, MaterialTheme.colorScheme.error, Modifier.size(24.dp)) })
    }
}
