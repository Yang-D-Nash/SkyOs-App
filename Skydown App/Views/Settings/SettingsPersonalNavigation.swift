import SwiftUI

enum SettingsPersonalArea: String, CaseIterable, Identifiable {
    case profile, membership, notifications, appearance, help
    var id: String { rawValue }
    var title: String {
        switch self {
        case .profile: return AppLocalized.text("settings.personal.profile", fallback: "Profil")
        case .membership: return AppLocalized.text("settings.personal.membership", fallback: "Abo")
        case .notifications: return AppLocalized.text("settings.personal.notifications", fallback: "Mitteilungen")
        case .appearance: return AppLocalized.text("settings.personal.appearance", fallback: "Darstellung")
        case .help: return AppLocalized.text("settings.personal.help", fallback: "Hilfe")
        }
    }
    var symbol: String {
        switch self {
        case .profile: return "person.crop.circle"
        case .membership: return "creditcard"
        case .notifications: return "bell"
        case .appearance: return "circle.lefthalf.filled"
        case .help: return "questionmark.circle"
        }
    }
    var context: String {
        switch self {
        case .profile: return AppLocalized.text("settings.personal.context.profile", fallback: "Profil und Kontozugang.")
        case .membership: return AppLocalized.text("settings.personal.context.membership", fallback: "Tarif, Nutzung und Käufe.")
        case .notifications: return AppLocalized.text("settings.personal.context.notifications", fallback: "Benachrichtigungen und Gerätesprache.")
        case .appearance: return AppLocalized.text("settings.personal.context.appearance", fallback: "Hell, dunkel oder automatisch.")
        case .help: return AppLocalized.text("settings.personal.context.help", fallback: "Antworten, Datenschutz und rechtliche Informationen.")
        }
    }
}

/// Account destinations, not another role selector or a permission source.
struct SettingsPersonalNavigation: View {
    @Binding var selection: SettingsPersonalArea
    let colorScheme: ColorScheme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        LazyVGrid(columns: typeSize.isAccessibilitySize ? [GridItem(.flexible())] :
            [GridItem(.adaptive(minimum: 104), spacing: 8)], spacing: 8) {
            ForEach(SettingsPersonalArea.allCases) { area in
                Button { selection = area } label: {
                    VStack(spacing: 6) {
                        Image(systemName: area.symbol).font(.system(size: 20)).accessibilityHidden(true)
                        Text(area.title).font(.caption.weight(selection == area ? .semibold : .regular))
                            .lineLimit(typeSize.isAccessibilitySize ? nil : 1).minimumScaleFactor(0.9)
                    }
                        .foregroundStyle(selection == area ? AppColors.accent(for: colorScheme) : AppColors.text(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .padding(.horizontal, 10)
                        .background(selection == area ? AppColors.accent(for: colorScheme).opacity(0.10) : .clear,
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .contentShape(Rectangle())
                }
                .buttonStyle(SkydownTactileButtonStyle())
                .accessibilityAddTraits(selection == area ? .isSelected : [])
                .accessibilityIdentifier("settings.personal.\(area.rawValue)")
            }
        }
        .accessibilityIdentifier("settings.personal.navigation")
    }
}
