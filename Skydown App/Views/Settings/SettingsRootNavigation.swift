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
        [.user] + (isSignedIn ? [.creatorOps] : []) + (isOwner ? [.ownerConsole] : [])
    }
    private func label(_ area: SettingsRootArea) -> (String, String) {
        switch area {
        case .user: return (AppLocalized.text("settings.root.personal", fallback: "My account"), "person.crop.circle")
        case .creatorOps: return (AppLocalized.text("settings.root.studio", fallback: "My tools"), "wrench.and.screwdriver")
        case .ownerConsole: return (AppLocalized.text("settings.root.command", fallback: "Administration"), "slider.horizontal.3")
        }
    }

    private var explanation: String {
        switch selection {
        case .user: return AppLocalized.text("settings.area.account_detail", fallback: "Your profile, account, privacy and help.")
        case .creatorOps: return AppLocalized.text("settings.area.tools_detail", fallback: "Personal tools and the areas available to you.")
        case .ownerConsole: return AppLocalized.text("settings.area.owner_detail", fallback: "Manage content, accounts and global app settings.")
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            AppQuickStartEntry()
            LazyVGrid(columns: typeSize.isAccessibilitySize ? [GridItem(.flexible())]
                      : [GridItem(.adaptive(minimum: 145))], spacing: 8) {
                ForEach(areas) { area in
                    let item = label(area)
                    Button { selection = area } label: {
                        HStack(spacing: 8) {
                            Image(systemName: item.1).accessibilityHidden(true)
                            Text(item.0).font(.subheadline.weight(.semibold))
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                            if selection == area { Image(systemName: "checkmark").accessibilityHidden(true) }
                        }
                        .padding(12).frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
                        .foregroundStyle(AppColors.text(for: scheme))
                        .background(AppColors.accent(for: scheme).opacity(selection == area ? 0.16 : 0.04),
                                    in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(
                            AppColors.accent(for: scheme).opacity(selection == area ? 0.6 : 0.12), lineWidth: 1))
                    }.buttonStyle(SkydownTactileButtonStyle())
                    .accessibilityAddTraits(selection == area ? .isSelected : [])
                }
            }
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
