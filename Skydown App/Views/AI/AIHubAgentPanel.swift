import SwiftUI

/// Phase 9: der Agent als Panel über dem einen KI-Chat – volle Agent-Funktion (Server-Aktionen,
/// Warteschlange, Doppel-Schutz, eigener Verlauf), aber kein eigener Bereich mehr. Schließen führt zum Chat zurück.
struct AIHubAgentPanel<Content: View>: View {
    let colorScheme: ColorScheme
    let onClose: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                Image(systemName: "bolt.fill").foregroundStyle(AppColors.accentMystic(for: colorScheme))
                    .accessibilityHidden(true)
                Text(AppLocalized.text("ai.hub.mode.agent", fallback: "Agent"))
                    .font(AppTypography.sectionHeadline).foregroundStyle(AppColors.text(for: colorScheme))
                Spacer(minLength: 0)
                SkydownToolbarAction(title: AppLocalized.text("ai.hub.back_to_chat", fallback: "Zurück zum Chat"),
                    systemImage: "xmark", prefersIconOnly: true, action: onClose)
                    .accessibilityIdentifier("ai.agent.panel.close")
            }
            .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
            .padding(.top, SkydownLayout.stackSpacingRelaxed)
            content
        }
        // Sheets erben die „Fertig“-Leiste der Wurzel nicht – hier genau eine.
        .skydownKeyboardDismissToolbar()
        .accessibilityIdentifier("ai.agent.panel")
    }
}
