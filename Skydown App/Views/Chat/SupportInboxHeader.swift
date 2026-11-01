import SwiftUI

struct SupportInboxHeader: View {
    let queue: Bool
    let assigned: Bool
    let compact: Bool
    @Environment(\.colorScheme) private var scheme
    private var title: String { queue ? "Support-Eingang" : assigned ? "Mir zugewiesen" : "Kontakt & Support" }
    var body: some View {
        if compact {
            SkydownScreenHeading(title: title, colorScheme: scheme).padding(16)
        } else {
            SkydownWorldSectionHeader(colorScheme: scheme, section: "Support", title: title,
                message: queue || assigned ? "Anfragen gezielt bearbeiten. Kein Zugriff auf private Nutzerchats."
                    : "Dein Anliegen direkt an uns. Live-Unterstützung ist anfragbar, aber nicht sofort zugesagt.",
                world: queue || assigned ? .administration : .connection) { EmptyView() }
        }
    }
}
