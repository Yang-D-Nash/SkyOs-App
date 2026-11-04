import SwiftUI

/// Only an awaited matching server receipt may show confirmation. Failures do not imply rollback.
struct AIConversationRenameFeedback: View {
    let applied: Bool
    let state: AIConversationTitleState
    let colorScheme: ColorScheme

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            SkydownLottieAccent(kind: cue, tint: AppColors.secondaryText(for: colorScheme))
                .frame(width: 22, height: 22)
            Text(message).font(AppTypography.bodyCaption)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var cue: SkydownLottieKind {
        switch state {
        case .pending: return .pending
        case .confirmed where applied: return .confirmation
        case .conflict: return .guidance
        default: return .attention
        }
    }

    private var message: String {
        switch state {
        case .pending: return "Cloudtitel wird geprüft. Du kannst deinen Entwurf weiter bearbeiten."
        case .confirmed where applied: return "Chattitel vom Server bestätigt."
        case .failed(let detail): return detail
        case .conflict: return "Der Cloudtitel wurde zwischenzeitlich geändert. Dein Entwurf bleibt erhalten. Prüfe den aktuellen Titel vor einem erneuten Speichern."
        default: return "Dieser Entwurf ist nicht bestätigt. Der Server kann eine vorherige Änderung bereits erhalten haben. Prüfe den aktuellen Chattitel."
        }
    }
}
