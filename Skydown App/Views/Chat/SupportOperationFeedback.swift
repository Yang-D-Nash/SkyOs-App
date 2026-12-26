import SwiftUI

/// Only presents the current operation; it neither retries nor promises an online support agent.
struct SupportOperationFeedback: View {
    let busy: Bool
    let error: String?
    let colorScheme: ColorScheme
    var busyTitle = "Bitte kurz warten"
    var busyMessage = "Deine Anfrage wird verarbeitet. Eine sofortige Antwort oder Live-Verbindung ist nicht zugesagt."
    var failureTitle = AppLocalized.text("support.experience.check_operation", fallback: "Check the operation")
    var recoveryMessage = "Prüfe zuerst Übersicht oder Verlauf. Eine fehlende Bestätigung heißt nicht, dass nichts ausgeführt wurde."

    var body: some View {
        Group {
            if busy {
                SkydownStatePanel(title: busyTitle, message: busyMessage, colorScheme: colorScheme,
                    isLoading: true, activityIndicator: AnyView(
                        SkydownLottieAccent(kind: .pending, tint: AppColors.accent(for: colorScheme))
                            .frame(width: 28, height: 20).transaction { $0.animation = nil }))
            } else if let error {
                SkydownStatePanel(title: failureTitle, message: error + "\n\n" + recoveryMessage,
                    colorScheme: colorScheme, tone: .error, statusIndicator: AnyView(
                        SkydownLottieAccent(kind: .attention, tint: AppColors.error(for: colorScheme))
                            .frame(width: 24, height: 24).transaction { $0.animation = nil }))
            }
        }
        .textSelection(.enabled)
    }
}
