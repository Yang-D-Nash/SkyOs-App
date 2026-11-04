package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.compose.runtime.key
import com.nash.skyos.ui.model.AgentInteractionPhase
import com.nash.skyos.ui.model.BotInteractionPhase

/** Existing phases to UI only: no retry, execution or saved-action confirmation. */
private data class AiRequestFeedback(
    val title: String,
    val message: String,
    val tone: SkydownFeedbackTone = SkydownFeedbackTone.Neutral,
    val loading: Boolean = false,
    val needsApproval: Boolean = false,
)

private const val busyMessage = "Du musst nicht erneut senden. Noch ist kein fertiges Ergebnis bestätigt."
private const val resultMessage = "Prüfe die Antwort und den Status einzelner Aktionen. Eine Antwort allein bestätigt keine gespeicherte Aufgabe oder Zahlung."

private fun botFeedback(phase: BotInteractionPhase): AiRequestFeedback? = when (phase) {
    BotInteractionPhase.Idle, BotInteractionPhase.Typing -> null
    BotInteractionPhase.Sending -> AiRequestFeedback("Anfrage wird gesendet", busyMessage, loading = true)
    BotInteractionPhase.Streaming -> AiRequestFeedback("Antwort entsteht", busyMessage, loading = true)
    BotInteractionPhase.ToolPending -> AiRequestFeedback("Bild wird vorbereitet", busyMessage, loading = true)
    BotInteractionPhase.Complete -> AiRequestFeedback("Antwort liegt vor", resultMessage)
    BotInteractionPhase.FaqAnswer -> AiRequestFeedback("Antwort aus der App-Hilfe", "Das ist eine Hilfeantwort, keine Prüfung deines Kontos oder deiner Bestellung.")
    BotInteractionPhase.Degraded -> AiRequestFeedback("Eingeschränkte Antwort", "Nicht alle Funktionen waren verfügbar. Prüfe die Hinweise in der Antwort.", SkydownFeedbackTone.Warning)
    BotInteractionPhase.Blocked -> AiRequestFeedback("Anfrage nicht freigegeben", "Prüfe den eingeblendeten Hinweis zu Zugang oder Nutzungsgrenzen. Erneutes Senden hebt eine Sperre nicht auf.", SkydownFeedbackTone.Warning)
    BotInteractionPhase.Retryable -> AiRequestFeedback("Antwort nicht abgeschlossen", "Prüfe zuerst den Verlauf und die Fehlermeldung. Ein bewusst erneut gesendeter Auftrag kann erneut Kontingent verbrauchen.", SkydownFeedbackTone.Error)
    BotInteractionPhase.OwnerDiagnostic -> AiRequestFeedback("Diagnosehinweis", "Prüfe den angezeigten Systemstatus. Ein Diagnosehinweis bestätigt keine geänderte Einstellung.")
}

private fun agentFeedback(phase: AgentInteractionPhase): AiRequestFeedback? = when (phase) {
    AgentInteractionPhase.Idle -> null
    AgentInteractionPhase.Planning -> AiRequestFeedback("Arbeitsplan entsteht", busyMessage, loading = true)
    AgentInteractionPhase.WebhookPending -> AiRequestFeedback("Verbindung zum Workflow wird aufgebaut", busyMessage, loading = true)
    AgentInteractionPhase.ExternalRunning -> AiRequestFeedback("Externer Dienst arbeitet", busyMessage, loading = true)
    AgentInteractionPhase.Executing -> AiRequestFeedback("Auftrag wird verarbeitet", busyMessage, loading = true)
    AgentInteractionPhase.ToolPending -> AiRequestFeedback("Werkzeug wird vorbereitet", busyMessage, loading = true)
    AgentInteractionPhase.AwaitingExternalAuth -> AiRequestFeedback("Verbindung braucht deine Freigabe", "Prüfe die Anmeldung beim angebundenen Dienst. Zugangsdaten gehören nicht in den Chat.", SkydownFeedbackTone.Warning, needsApproval = true)
    AgentInteractionPhase.AwaitingConfirmation -> AiRequestFeedback("Deine Bestätigung fehlt noch", "Prüfe die vorgeschlagenen Schritte, bevor du sie ausdrücklich bestätigst.", SkydownFeedbackTone.Warning, needsApproval = true)
    AgentInteractionPhase.WaitingReconnect -> AiRequestFeedback("Auftrag wartet auf Verbindung", "Der Auftrag wartet lokal und kann bei Verbindung fortgesetzt werden. Bitte nicht doppelt senden.", SkydownFeedbackTone.Warning)
    AgentInteractionPhase.Completed -> AiRequestFeedback("Ergebnis liegt vor", resultMessage)
    AgentInteractionPhase.ExternalCompleted -> AiRequestFeedback("Externer Dienst meldet Abschluss", "Prüfe den zurückgemeldeten Status und die Ergebnisse. Das ist keine unabhängige Bestätigung jeder Aktion.")
    AgentInteractionPhase.Partial -> AiRequestFeedback("Nur teilweise abgeschlossen", "Prüfe erledigte und offene Schritte einzeln, bevor du einen Auftrag wiederholst.", SkydownFeedbackTone.Warning)
    AgentInteractionPhase.ExternalFailed, AgentInteractionPhase.Failed, AgentInteractionPhase.Retryable -> AiRequestFeedback("Abschluss nicht bestätigt", "Prüfe die Fehlermeldung und bereits ausgeführte Schritte. Erneutes Senden kann Aktionen oder Kosten wiederholen.", SkydownFeedbackTone.Error)
    AgentInteractionPhase.Cancelled -> AiRequestFeedback("Lauf abgebrochen", "Ein Abbruch macht bereits ausgeführte Schritte nicht automatisch rückgängig.", SkydownFeedbackTone.Warning)
    AgentInteractionPhase.FallbackInternal -> AiRequestFeedback("Interne Antwort statt externem Ablauf", "Der externe Ablauf ist damit nicht bestätigt. Prüfe die Hinweise im Ergebnis.", SkydownFeedbackTone.Warning)
    AgentInteractionPhase.Blocked -> AiRequestFeedback("Auftrag nicht freigegeben", "Prüfe Zugang, Nutzungsgrenzen und die angezeigte Fehlermeldung. Erneutes Senden hebt keine Sperre auf.", SkydownFeedbackTone.Warning)
    AgentInteractionPhase.OwnerDiagnostic -> AiRequestFeedback("Diagnosehinweis", "Prüfe den angezeigten Systemstatus. Ein Diagnosehinweis bestätigt keine geänderte Einstellung.")
}

@Composable
fun AiRequestStatusCard(phase: BotInteractionPhase) { key(phase) { AiRequestStatusCard(botFeedback(phase)) } }

@Composable
fun AiRequestStatusCard(phase: AgentInteractionPhase) { key(phase) { AiRequestStatusCard(agentFeedback(phase)) } }

@Composable
private fun AiRequestStatusCard(feedback: AiRequestFeedback?) {
    if (feedback != null) key(feedback.title) {
        AiRequestStatusNotice(title = feedback.title, message = feedback.message, loading = feedback.loading,
            needsApproval = feedback.needsApproval, tone = feedback.tone)
    }
}
