import SwiftUI

/// Small persistent navigation affordance; no role or account authority.
struct SettingsPersonalMenu: View {
    let selection: SettingsPersonalArea
    let onSelect: (SettingsPersonalArea) -> Void

    var body: some View {
        Menu {
            ForEach(SettingsPersonalArea.allCases) { area in
                Button { onSelect(area) } label: {
                    Label(area.title, systemImage: selection == area ? "checkmark" : area.symbol)
                }
            }
        } label: {
            Image(systemName: "square.grid.2x2").frame(minWidth: 44, minHeight: 44)
        }
        .accessibilityLabel(AppLocalized.text("settings.personal.choose", fallback: "Bereich wählen"))
        .accessibilityValue(selection.title)
        .accessibilityIdentifier("settings.personal.choose")
    }
}

struct SettingsPersonalContextHeader: View {
    let selection: SettingsPersonalArea
    let colorScheme: ColorScheme

    var body: some View {
        // Der Reiter darüber nennt den Bereich schon; hier nur noch der Kontextsatz (vorher dreifacher Titel, Audit 04.12.).
        Text(selection.context).font(AppTypography.bodyCaption)
            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel("\(selection.title). \(selection.context)")
            .accessibilityAddTraits(.isHeader)
        .padding(.vertical, SkydownLayout.stackSpacingMicro)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityIdentifier("settings.personal.context")
    }
}
