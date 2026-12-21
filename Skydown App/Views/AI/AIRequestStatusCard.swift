import SwiftUI

/// Presentation of existing phases only; never retries, executes or confirms a saved action.
private struct AIRequestFeedback {
    let title: String
    let message: String
    var tone: SkydownFeedbackTone = .neutral
    var loading = false
    var needsApproval = false

    static let busyMessage = "Du musst nicht erneut senden. Noch ist kein fertiges Ergebnis bestätigt."
    static let resultMessage = "Prüfe die Antwort und den Status einzelner Aktionen. Eine Antwort allein bestätigt keine gespeicherte Aufgabe oder Zahlung."

    static func bot(_ phase: BotInteractionPhase) -> Self? {
        switch phase {
        case .idle, .typing: return nil
        case .sending: return .init(title: "Anfrage wird gesendet", message: busyMessage, loading: true)
        case .streaming: return .init(title: "Antwort entsteht", message: busyMessage, loading: true)
        case .toolPending: return .init(title: "Bild wird vorbereitet", message: busyMessage, loading: true)
        case .complete: return .init(title: "Antwort liegt vor", message: resultMessage)
        case .faqAnswer: return .init(title: "Antwort aus der App-Hilfe", message: "Das ist eine Hilfeantwort, keine Prüfung deines Kontos oder deiner Bestellung.")
        case .degraded: return .init(title: "Eingeschränkte Antwort", message: "Nicht alle Funktionen waren verfügbar. Prüfe die Hinweise in der Antwort.", tone: .warning)
        case .blocked: return .init(title: "Anfrage nicht freigegeben", message: "Prüfe den eingeblendeten Hinweis zu Zugang oder Nutzungsgrenzen. Erneutes Senden hebt eine Sperre nicht auf.", tone: .warning)
        case .retryable: return .init(title: "Antwort nicht abgeschlossen", message: "Dein Text bleibt im Entwurf. Du kannst ihn prüfen oder erneut senden. Ein neuer Versuch kann Kontingent verbrauchen.", tone: .error)
        case .ownerDiagnostic: return .init(title: "Diagnosehinweis", message: "Prüfe den angezeigten Systemstatus. Ein Diagnosehinweis bestätigt keine geänderte Einstellung.")
        }
    }

    static func agent(_ phase: AgentInteractionPhase) -> Self? {
        switch phase {
        case .idle: return nil
        case .planning: return .init(title: "Arbeitsplan entsteht", message: busyMessage, loading: true)
        case .webhookPending: return .init(title: "Verbindung zum Workflow wird aufgebaut", message: busyMessage, loading: true)
        case .externalRunning: return .init(title: "Externer Dienst arbeitet", message: busyMessage, loading: true)
        case .executing: return .init(title: "Auftrag wird verarbeitet", message: busyMessage, loading: true)
        case .toolPending: return .init(title: "Werkzeug wird vorbereitet", message: busyMessage, loading: true)
        case .awaitingExternalAuth: return .init(title: "Verbindung braucht deine Freigabe", message: "Prüfe die Anmeldung beim angebundenen Dienst. Zugangsdaten gehören nicht in den Chat.", tone: .warning, needsApproval: true)
        case .awaitingConfirmation: return .init(title: "Deine Bestätigung fehlt noch", message: "Prüfe die vorgeschlagenen Schritte, bevor du sie ausdrücklich bestätigst.", tone: .warning, needsApproval: true)
        case .waitingReconnect: return .init(title: "Auftrag wartet auf Verbindung", message: "Der Auftrag wartet lokal und kann bei Verbindung fortgesetzt werden. Bitte nicht doppelt senden.", tone: .warning)
        case .completed: return .init(title: "Ergebnis liegt vor", message: resultMessage)
        case .externalCompleted: return .init(title: "Externer Dienst meldet Abschluss", message: "Prüfe den zurückgemeldeten Status und die Ergebnisse. Das ist keine unabhängige Bestätigung jeder Aktion.")
        case .partial: return .init(title: "Nur teilweise abgeschlossen", message: "Prüfe erledigte und offene Schritte einzeln, bevor du einen Auftrag wiederholst.", tone: .warning)
        case .externalFailed, .failed, .retryable: return .init(title: AppLocalized.text("ai.agent.completion_not_confirmed", fallback: "Abschluss nicht bestätigt"), message: "Prüfe die Fehlermeldung und bereits ausgeführte Schritte. Erneutes Senden kann Aktionen oder Kosten wiederholen.", tone: .error)
        case .cancelled: return .init(title: "Lauf abgebrochen", message: "Ein Abbruch macht bereits ausgeführte Schritte nicht automatisch rückgängig.", tone: .warning)
        case .fallbackInternal: return .init(title: "Interne Antwort statt externem Ablauf", message: "Der externe Ablauf ist damit nicht bestätigt. Prüfe die Hinweise im Ergebnis.", tone: .warning)
        case .blocked: return .init(title: "Auftrag nicht freigegeben", message: "Prüfe Zugang, Nutzungsgrenzen und die angezeigte Fehlermeldung. Erneutes Senden hebt keine Sperre auf.", tone: .warning)
        case .ownerDiagnostic: return .init(title: "Diagnosehinweis", message: "Prüfe den angezeigten Systemstatus. Ein Diagnosehinweis bestätigt keine geänderte Einstellung.")
        }
    }
}

struct AIRequestStatusCard: View {
    private let feedback: AIRequestFeedback?
    private let phaseKey: String
    private let slowAfterSeconds: Int?
    @State private var showsSlowHint = false
    let colorScheme: ColorScheme
    init(phase: BotInteractionPhase, colorScheme: ColorScheme) {
        feedback = AIRequestFeedback.bot(phase); self.colorScheme = colorScheme
        phaseKey = "bot.\(String(describing: phase))"
        slowAfterSeconds = phase == .sending ? 8 : (phase == .toolPending ? 15 : nil)
    }
    init(phase: AgentInteractionPhase, colorScheme: ColorScheme) {
        feedback = AIRequestFeedback.agent(phase); self.colorScheme = colorScheme
        phaseKey = "agent.\(String(describing: phase))"
        slowAfterSeconds = nil
    }
    var body: some View {
        if let feedback {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                AIRequestStatusNotice(title: feedback.title, message: feedback.message, loading: feedback.loading,
                    needsApproval: feedback.needsApproval, tone: feedback.tone, colorScheme: colorScheme)
                    .id(phaseKey + feedback.title)
                if showsSlowHint, slowAfterSeconds != nil {
                    Text(AppLocalized.text("ai.request.still_waiting", fallback: "Still waiting for the result. You can stop this request; it won't be sent again automatically."))
                        .font(AppTypography.bodyCaption)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                }
            }
            .task(id: phaseKey) {
                showsSlowHint = false
                guard let slowAfterSeconds else { return }
                do {
                    try await Task.sleep(for: .seconds(slowAfterSeconds))
                    try Task.checkCancellation()
                    showsSlowHint = true
                } catch { return }
            }
        }
    }
}
