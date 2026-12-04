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
/// SKYDOWN Deep, Phase 7: eine ruhige Reihe statt 3+2-Raster; Auswahl als Lichtstrich, keine Kästen.
struct SettingsPersonalNavigation: View {
    @Binding var selection: SettingsPersonalArea
    let colorScheme: ColorScheme
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var marker

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(spacing: 8) { items }
            } else {
                HStack(spacing: 0) { items }
            }
        }
        .animation(reduceMotion ? nil : .spring(response: 0.36, dampingFraction: 0.82), value: selection)
        .accessibilityIdentifier("settings.personal.navigation")
    }

    private var items: some View {
        ForEach(SettingsPersonalArea.allCases) { area in
            let isSelected = selection == area
            Button { selection = area } label: {
                VStack(spacing: 6) {
                    Image(systemName: area.symbol).font(.system(size: 20)).accessibilityHidden(true)
                    Text(area.title).font(.inter(.caption).weight(isSelected ? .semibold : .regular))
                        .lineLimit(typeSize.isAccessibilitySize ? nil : 1).minimumScaleFactor(0.75)
                    ZStack {
                        Capsule().fill(.clear).frame(width: 18, height: 3)
                        if isSelected {
                            Capsule().fill(AppColors.accent(for: colorScheme)).frame(width: 18, height: 3)
                                .shadow(color: AppColors.accent(for: colorScheme).opacity(0.6), radius: 4)
                                .matchedGeometryEffect(id: "settings.personal.marker", in: marker)
                        }
                    }
                    .accessibilityHidden(true)
                }
                .foregroundStyle(isSelected ? AppColors.accent(for: colorScheme)
                    : AppColors.secondaryText(for: colorScheme))
                .frame(maxWidth: .infinity, minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(SkydownTactileButtonStyle())
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .accessibilityIdentifier("settings.personal.\(area.rawValue)")
        }
    }
}
