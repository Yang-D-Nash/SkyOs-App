import SwiftUI

/// Keeps recoverable errors distinct from conversation content without hiding the full explanation.
/// Premium-Audit 04.12.: ohne Kasten, die volle Erklärung steht sichtbar im Fluss (kein Dialog,
/// der nur denselben Satz wiederholt). Ein Ladefehler heißt nicht „Aktion nicht bestätigt“ und
/// trägt keinen Sende-Hinweis; der bleibt Schreibaktionen vorbehalten.
struct DirectChatNotice: View {
    let message: String
    var loadFailure = false
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            SkydownLottieAccent(kind: .attention, tint: AppColors.error(for: scheme))
                .frame(width: 20, height: 20).id(message)
                .transition(.identity).transaction { $0.animation = nil }
            VStack(alignment: .leading, spacing: 4) {
                Text(loadFailure ? "Chats nicht geladen" : "Aktion nicht bestätigt")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.error(for: scheme))
                    .accessibilityAddTraits(.isHeader)
                Text(message).font(.subheadline)
                    .foregroundStyle(AppColors.text(for: scheme))
                    .fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
                if !loadFailure {
                    Text(AppLocalized.text("chat.direct_chat_notice.check_the_explanation_before", fallback: "Prüfe die Erklärung, bevor du erneut sendest oder eine Aktion wiederholst."))
                        .font(.footnote).foregroundStyle(AppColors.secondaryText(for: scheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 6)
    }
}
