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
    private func label(_ area: SettingsRootArea) -> (String, String) {
        switch area {
        case .user: return (AppLocalized.text("settings.root.personal", fallback: "My account"), "person.crop.circle")
        case .creatorOps: return (AppLocalized.text("settings.root.studio", fallback: "My tools"), "wrench.and.screwdriver")
        case .ownerConsole: return (AppLocalized.text("settings.root.command", fallback: "Administration"), "slider.horizontal.3")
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
            LazyVGrid(columns: typeSize.isAccessibilitySize ? [GridItem(.flexible())]
                      : [GridItem(.adaptive(minimum: SettingsAreaTokens.minimumWidth))], spacing: SettingsAreaTokens.gap) {
                ForEach(areas) { area in
                    let item = label(area)
                    SettingsAreaButton(title: item.0, symbol: item.1, selected: visibleSelection == area,
                        scheme: scheme) { selection = area }
                }
            }
            Text(explanation)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
        .accessibilityIdentifier("settings.area_navigation")
    }
}
