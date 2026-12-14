import SwiftUI

struct DirectChatBubbleMetadata: View {
    let sentAt: Date
    let own: Bool
    let copied: Bool
    let scheme: ColorScheme

    var body: some View {
        HStack(spacing: 4) {
            if copied {
                Label(AppLocalized.text("share.text_copied", fallback: "Text copied"), systemImage: "doc.on.doc")
                    .accessibilityHidden(true)
            } else {
                Text(sentAt, format: .dateTime.hour().minute()).monospacedDigit()
            }
            if own {
                Image(systemName: "checkmark")
                    .accessibilityLabel(AppLocalized.text("chat.direct_chat_message_bubble.confirmed_by_server", fallback: "Vom Server bestätigt"))
                    .accessibilityHint(AppLocalized.text("chat.direct_chat_message_bubble.confirmed_by_server_no", fallback: "Vom Server bestätigt. Keine Zustell- oder Lesebestätigung."))
            }
        }
        .font(.caption2.weight(.medium)).lineLimit(1)
        .foregroundStyle(AppColors.secondaryText(for: scheme).opacity(0.75))
        .transition(.opacity)
    }
}
