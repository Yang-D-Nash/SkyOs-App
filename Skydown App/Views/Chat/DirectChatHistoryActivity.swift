import SwiftUI

/// A real foreground history operation, not typing, delivery or a progress estimate.
struct DirectChatHistoryActivity: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingPill) {
            SkydownLottieAccent(kind: .pending, tint: AppColors.accent(for: scheme))
                .frame(width: 20, height: 20).transaction { $0.animation = nil }
            Text(AppLocalized.text("chat.direct_chat_history_activity.updating_messages", fallback: "Nachrichten werden aktualisiert …"))
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: scheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
