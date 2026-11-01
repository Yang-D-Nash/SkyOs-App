import SwiftUI

/// Orientation only; no fabricated presence, counts or message previews.
struct DirectChatInboxHeader: View {
    let canCompose: Bool
    var compact = false
    let onCompose: () -> Void
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        if compact {
            SkydownScreenHeading(title: "Deine Gespräche", colorScheme: scheme)
                .padding(16)
        } else {
            SkydownWorldSectionHeader(colorScheme: scheme, section: "Chats", title: "Deine Gespräche",
                message: "Du entscheidest, welche Anfragen du annimmst. Hilfe und Support findest du direkt darunter.",
                world: .connection) {
                SkydownBrandActionButton(title: "Neues Gespräch", systemImage: "square.and.pencil",
                    accent: AppColors.accent(for: scheme), colorScheme: scheme, isEnabled: canCompose, action: onCompose)
                    .accessibilityIdentifier("chat.inbox.compose")
            }
        }
    }
}
