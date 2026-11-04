import SwiftUI

/// Editorial service list. Prices are supplied copy, not checkout quotations.
struct StudioServiceMenu: View {
    let packages: [NicmaProducerPackage]
    let colorScheme: ColorScheme
    @State private var expandedIndex: Int?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var revision: [String] { packages.flatMap { [$0.title, $0.price, $0.detail] } }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
            SkydownScreenHeading(
                title: AppLocalized.text("studio.services.title", fallback: "Your sound. The next step."),
                colorScheme: colorScheme,
                subtitle: AppLocalized.text("studio.services.subtitle", fallback: "Production · Recording · Mixing · Mastering")
            )
            Text(AppLocalized.text("studio.services.instructions", fallback: "Tap a service to see its scope and details."))
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(packages.enumerated()), id: \.offset) { index, package in
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                        Text(String(format: "%02d", index + 1))
                            .font(AppTypography.sectionEyebrow)
                            .monospacedDigit()
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .accessibilityHidden(true)
                        DisclosureGroup(isExpanded: Binding(get: { expandedIndex == index }, set: { expandedIndex = $0 ? index : nil })) {
                            Text(package.detail)
                                .font(AppTypography.body)
                                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                                .fixedSize(horizontal: false, vertical: true)
                                .textSelection(.enabled).padding(.top, 8)
                        } label: {
                            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                                Text(package.title)
                                    .font(AppTypography.cardTitle)
                                    .foregroundStyle(AppColors.text(for: colorScheme))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .accessibilityAddTraits(.isHeader)
                                Text(package.price)
                                    .font(AppTypography.listTitle)
                                    .foregroundStyle(expandedIndex == index
                                        ? AppColors.text(for: colorScheme) : AppColors.secondaryText(for: colorScheme))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(minHeight: SkydownLayout.minimumTouchTarget)
                        }
                        .tint(AppColors.accentMystic(for: colorScheme))
                    }
                    .padding(.vertical, SkydownLayout.cardPadding)
                    .padding(.leading, SkydownLayout.stackSpacingCompact)
                    .overlay(alignment: .leading) {
                        Rectangle().fill(AppColors.accentMystic(for: colorScheme).opacity(expandedIndex == index ? 0.6 : 0.12))
                            .frame(width: 2).allowsHitTesting(false).accessibilityHidden(true)
                    }
                    if index < packages.count - 1 { Divider() }
                }
            }
            Text(AppLocalized.text("studio.services.next_step", fallback: "Choose a service and use the contact links above to discuss scope and availability. Nothing is booked here."))
                .font(AppTypography.bodyCaption)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityIdentifier("studio.services.menu")
        .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: expandedIndex)
        .onChange(of: revision) { _, _ in expandedIndex = nil }
    }
}
