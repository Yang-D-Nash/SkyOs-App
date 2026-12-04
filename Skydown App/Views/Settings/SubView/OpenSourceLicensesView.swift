import SwiftUI

/// Open-Source-Lizenzen (Settings → Rechtliches). One entry per bundled typeface with name, copyright,
/// licence type and the full licence text from `Resources/Licenses`. Android twin: `OpenSourceLicensesSheet`.
/// Only the title uses a display face so the licence text itself stays in Inter.
struct OpenSourceLicensesView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var expanded: Set<String> = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                        Text(AppLocalized.text("settings.legal.open_source_licenses", fallback: "Open-source licences"))
                            .appTextStyle(.headlineSmall)
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        Text(AppLocalized.text(
                            "open_source_licenses.intro",
                            fallback: "Typefaces bundled with Skydown, with copyright, licence type and the full licence text."
                        ))
                        .appTextStyle(.bodyMedium)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    }

                    ForEach(SkydownFontLicense.bundledFonts) { license in
                        entry(license)
                    }
                }
                .padding(SkydownLayout.screenHorizontalPadding)
            }
            .navigationTitle(AppLocalized.text("settings.legal.open_source_licenses", fallback: "Open-source licences"))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownToolbarActionButton(
                        title: AppLocalized.text("common.done", fallback: "Done"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: AppTypography.buttonLabel,
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: { dismiss() }
                    )
                }
            }
            .background {
                ZStack {
                    AppColors.primaryBackground(for: colorScheme)
                    SkydownAtmosphereBackdrop(colorScheme: colorScheme, world: .administration, showsBrandMark: false)
                }
                .ignoresSafeArea()
            }
        }
    }

    private func entry(_ license: SkydownFontLicense) -> some View {
        let isExpanded = expanded.contains(license.id)
        return VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
            Text(license.name)
                .font(AppTypography.listTitle)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .accessibilityAddTraits(.isHeader)
            Text(license.role)
                .font(AppTypography.bodyCaption)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            Text(license.copyright)
                .appTextStyle(.bodySmall)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .textSelection(.enabled)
            Text(String(
                format: AppLocalized.text("open_source_licenses.type_format", fallback: "Licence: %@"),
                license.licenseName
            ))
            .appTextStyle(.bodySmall)
            .foregroundStyle(AppColors.secondaryText(for: colorScheme))

            Button {
                if isExpanded { expanded.remove(license.id) } else { expanded.insert(license.id) }
            } label: {
                Text(isExpanded
                    ? AppLocalized.text("open_source_licenses.hide_text", fallback: "Hide licence text")
                    : AppLocalized.text("open_source_licenses.show_text", fallback: "Show licence text"))
                    .font(AppTypography.buttonLabel)
                    .foregroundStyle(AppColors.accent(for: colorScheme))
                    .frame(minHeight: 44, alignment: .leading)
            }
            .buttonStyle(.plain)
            .accessibilityValue(isExpanded
                ? AppLocalized.text("open_source_licenses.expanded", fallback: "Expanded")
                : AppLocalized.text("open_source_licenses.collapsed", fallback: "Collapsed"))

            if isExpanded {
                Text(license.fullText ?? "—")
                    .appTextStyle(.bodySmall)
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(colorScheme: colorScheme, cornerRadius: SkydownLayout.tightRadius, appearance: .quiet)
    }
}
