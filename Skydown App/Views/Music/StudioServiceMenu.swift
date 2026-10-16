import SwiftUI

/// Editorial service list. Prices are supplied copy, not checkout quotations.
struct StudioServiceMenu: View {
    let packages: [NicmaProducerPackage]
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
            SkydownScreenHeading(
                title: AppLocalized.text("studio.services.title", fallback: "Your sound. The next step."),
                colorScheme: colorScheme,
                subtitle: AppLocalized.text("studio.services.subtitle", fallback: "Production · Recording · Mixing · Mastering")
            )
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(packages.enumerated()), id: \.offset) { index, package in
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                        Text(String(format: "%02d", index + 1))
                            .font(AppTypography.sectionEyebrow)
                            .monospacedDigit()
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .accessibilityHidden(true)
                        SkydownActionGroup {
                            Text(package.title)
                                .font(AppTypography.cardTitle)
                                .foregroundStyle(AppColors.text(for: colorScheme))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .accessibilityAddTraits(.isHeader)
                            Text(package.price)
                                .font(AppTypography.metricLabel)
                                .foregroundStyle(AppColors.text(for: colorScheme))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Text(package.detail)
                            .font(AppTypography.body)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.vertical, SkydownLayout.cardPadding)
                    if index < packages.count - 1 { Divider() }
                }
            }
            Text(AppLocalized.text("studio.services.contact_hint", fallback: "For scope and availability, use the studio contact links below. Viewing these services does not make a booking."))
                .font(AppTypography.bodyCaption)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityIdentifier("studio.services.menu")
    }
}
