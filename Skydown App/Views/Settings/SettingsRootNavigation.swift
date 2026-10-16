import SwiftUI

enum SettingsRootArea: String, CaseIterable, Identifiable {
    case user, creatorOps, ownerConsole
    var id: String { rawValue }
}

/// Explains destinations without granting permissions or owning account state.
struct SettingsRootNavigation: View {
    @Binding var selection: SettingsRootArea
    let isSignedIn: Bool
    let isOwner: Bool

    private var explanation: String {
        switch selection {
        case .user: return "Dein Profil, Konto, Datenschutz und Hilfe."
        case .creatorOps: return "Persönliche Werkzeuge und die für dich freigegebenen Bereiche."
        case .ownerConsole: return "Inhalte, Konten und globale App-Einstellungen verwalten."
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Picker(AppLocalized.text("settings.experience_layer.title", fallback: "Einstellungsbereich"), selection: $selection) {
                Label(AppLocalized.text("settings.root.personal", fallback: "Mein Konto"), systemImage: "person.crop.circle").tag(SettingsRootArea.user)
                if isSignedIn {
                    Label(AppLocalized.text("settings.root.studio", fallback: "Meine Werkzeuge"), systemImage: "wrench.and.screwdriver").tag(SettingsRootArea.creatorOps)
                }
                if isOwner {
                    Label(AppLocalized.text("settings.root.command", fallback: "Verwaltung"), systemImage: "slider.horizontal.3").tag(SettingsRootArea.ownerConsole)
                }
            }
            .pickerStyle(.menu)
            .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
            Text(explanation)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
        .background(.regularMaterial)
        .accessibilityIdentifier("settings.area_navigation")
    }
}
