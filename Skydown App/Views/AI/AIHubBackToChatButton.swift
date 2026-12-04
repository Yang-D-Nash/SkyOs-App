import SwiftUI

/// Phase 9: der Agent ist ein Weg aus dem einen Chat, kein eigener Bereich – ein Tipp führt zurück.
struct AIHubBackToChatButton: View {
    let colorScheme: ColorScheme
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(AppLocalized.text("ai.hub.back_to_chat", fallback: "Zurück zum Chat"), systemImage: "chevron.backward")
                .font(.inter(.subheadline).weight(.semibold))
                .foregroundStyle(AppColors.accent(for: colorScheme))
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityIdentifier("ai.hub.back_to_chat")
    }
}
