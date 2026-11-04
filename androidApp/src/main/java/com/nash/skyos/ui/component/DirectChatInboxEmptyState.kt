package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.key
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.model.DirectChatInboxPresentation

/** Describes the loaded window; no global count, auto-fetch or fabricated presence. */
@Composable
internal fun DirectChatInboxEmptyState(mode: DirectChatInboxPresentation, hasMore: Boolean, canCompose: Boolean,
    onClearSearch: () -> Unit, onCompose: () -> Unit) {
    val title = when (mode) {
        DirectChatInboxPresentation.Working -> "Chatvorgang wird bearbeitet"
        DirectChatInboxPresentation.Unavailable -> "Chatübersicht prüfen"
        DirectChatInboxPresentation.NoResults -> "Kein passender Chat in dieser Ansicht"
        DirectChatInboxPresentation.Empty -> "Hier sind noch keine Gespräche"
    }
    val more = if (hasMore) " Weitere Chats kannst du unten bewusst laden." else ""
    val message = when (mode) {
        DirectChatInboxPresentation.Working -> "Bitte warte auf die Rückmeldung und löse die Aktion nicht mehrfach aus."
        DirectChatInboxPresentation.Unavailable -> "Prüfe den Hinweis über dieser Übersicht. Die geladene Ansicht ist leer; eine vollständige Aktualisierung ist damit nicht bestätigt."
        DirectChatInboxPresentation.NoResults -> "Die Suche umfasst nur die bereits geladenen Chats. Passe den Namen an oder lösche den Suchtext." + more
        DirectChatInboxPresentation.Empty -> "Starte mit einem exakten Chatnamen. Neue Kontakte erscheinen zuerst als Anfrage." + more
    }
    val cue = when (mode) {
        DirectChatInboxPresentation.Working -> SkydownLottieCue.Pending
        DirectChatInboxPresentation.Unavailable -> SkydownLottieCue.Attention
        else -> SkydownLottieCue.Guidance
    }
    val accent = if (mode == DirectChatInboxPresentation.Unavailable) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.primary
    val indicator: @Composable () -> Unit = { SkydownLottieAccent(cue, accent, Modifier.size(24.dp)) }
    key(mode) {
        SkydownPremiumStatePanel(title = title, body = message,
            loading = mode == DirectChatInboxPresentation.Working,
            tone = if (mode == DirectChatInboxPresentation.Unavailable) SkydownFeedbackTone.Error else SkydownFeedbackTone.Neutral,
            actionLabel = if (mode.canClearSearch) "Suchtext löschen" else if (mode.canCompose(canCompose)) "Mit Chatnamen starten" else null,
            onAction = if (mode.canClearSearch) onClearSearch else if (mode.canCompose(canCompose)) onCompose else null,
            activityIndicator = if (mode == DirectChatInboxPresentation.Working) indicator else null,
            statusIndicator = if (mode == DirectChatInboxPresentation.Working) null else indicator)
    }
}
