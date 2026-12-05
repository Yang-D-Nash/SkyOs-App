import SwiftUI

/// A long request must not replace the message timeline. Status is not a live-availability claim.
struct SupportConversationSummary: View {
    let title: String
    let details: String
    let status: String
    @State private var expanded = false
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var statusText: String {
        switch status {
        case "in_progress": return "Support hat übernommen. Nachrichten werden beim Aktualisieren geladen."
        case "closed": return "Anfrage geschlossen. Der Verlauf bleibt lesbar."
        case "requested", "assigned": return "Wartet auf Übernahme. Noch keine Live-Verbindung."
        default: return "Status noch nicht bestätigt. Bitte aktualisieren."
        }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.inter(.headline)).foregroundStyle(AppColors.text(for: scheme))
                .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            Text(statusText).font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: scheme))
            DisclosureGroup(isExpanded: $expanded.animation(reduceMotion ? nil : SkydownMotion.statusTransition)) {
                ScrollView { Text(details).font(AppTypography.body).foregroundStyle(AppColors.text(for: scheme))
                    .textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading) }.frame(maxHeight: 160)
            } label: { Label(AppLocalized.text("chat.support_conversation_summary.show_request", fallback: "Anliegen anzeigen"), systemImage: "text.alignleft").frame(minHeight: 44) }
        }
        .padding(16).skydownPanelSurface(colorScheme: scheme, cornerRadius: SkydownLayout.elevatedPanelRadius, appearance: .quiet)
    }
}
