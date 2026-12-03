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
        HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
            Image(systemName: selection.symbol).font(.system(size: 21, weight: .medium))
                .foregroundStyle(AppColors.accent(for: colorScheme)).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(selection.title).font(AppTypography.sectionTitle)
                    .foregroundStyle(AppColors.text(for: colorScheme)).accessibilityAddTraits(.isHeader)
                Text(selection.context).font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }.fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, SkydownLayout.stackSpacingMicro)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityIdentifier("settings.personal.context")
    }
}
