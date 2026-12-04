import SwiftUI

/// Legal-section entry to the Open-Source-Lizenzen screen (kept out of the legacy SettingsView root).
struct SettingsOpenSourceLicensesButton: View {
    let colorScheme: ColorScheme
    let action: () -> Void

    var body: some View {
        SkydownBrandActionButton(
            title: AppLocalized.text("settings.legal.open_source_licenses", fallback: "Open-source licences"),
            systemImage: "text.book.closed",
            accent: AppColors.accentMystic(for: colorScheme),
            colorScheme: colorScheme,
            role: .muted,
            font: .inter(.subheadline).weight(.semibold),
            cornerRadius: SkydownLayout.denseRadius,
            verticalPadding: 10,
            action: action
        )
        .accessibilityIdentifier("settings.legal.open_source_licenses")
    }
}
