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
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.colorScheme) private var scheme

    private var areas: [SettingsRootArea] {
        [.user] + (isSignedIn ? [.creatorOps] : []) + (isSignedIn && isOwner ? [.ownerConsole] : [])
    }
    private var visibleSelection: SettingsRootArea { areas.contains(selection) ? selection : .user }
    private func label(_ area: SettingsRootArea) -> String {
        switch area {
        case .user: return AppLocalized.text("settings.root.personal", fallback: "Account")
        case .creatorOps: return AppLocalized.text("settings.root.studio", fallback: "Tools")
        case .ownerConsole: return AppLocalized.text("settings.root.command", fallback: "Admin")
        }
    }

    private var explanation: String {
        switch visibleSelection {
        case .user: return AppLocalized.text("settings.area.account_detail", fallback: "Your profile, account, privacy and help.")
        case .creatorOps: return AppLocalized.text("settings.area.tools_detail", fallback: "Personal tools and the areas available to you.")
        case .ownerConsole: return AppLocalized.text("settings.area.owner_detail", fallback: "Manage content, accounts and global app settings.")
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            AppQuickStartEntry()
            // Nur eine Wahl (Gast) = keine Wahl: kein Auswahlkasten, keine Erklärung (Premium-Audit 04.12.).
            // Eine Zeile Textsegmente statt Kachelraster: kurze Labels, nichts abgeschnitten (vorher „Meine Werkzeu…“).
            if areas.count > 1 {
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: SettingsAreaTokens.gap))
                : AnyLayout(HStackLayout(spacing: SettingsAreaTokens.gap))
            layout {
                ForEach(areas) { area in
                    SettingsAreaButton(title: label(area), selected: visibleSelection == area,
                        scheme: scheme) { selection = area }
                }
            }
            Text(explanation)
                .font(.inter(.caption))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.bottom, 8)
        .accessibilityIdentifier("settings.area_navigation")
    }
}
