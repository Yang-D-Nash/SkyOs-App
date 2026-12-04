import SwiftUI

/// Local brand stage. No timers, downloads or execution state of its own.
struct PromptStageHeader: View {
    let title: String
    let subtitle: String
    let symbol: String
    let accent: Color
    let colorScheme: ColorScheme
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Image("SkydownBrandLogo")
                    .resizable().renderingMode(.original).scaledToFit()
                    .frame(width: 52, height: 52)
                    .accessibilityHidden(true)
                Image(systemName: symbol).foregroundStyle(accent).accessibilityHidden(true)
                Spacer(minLength: 0)
                SkydownPremiumIconAction(
                    systemImage: "xmark", tint: AppColors.text(for: colorScheme),
                    colorScheme: colorScheme, size: 44, iconSize: 16,
                    accessibilityLabel: AppLocalized.text("common.close", fallback: "Close"), action: onDismiss)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)

            SkydownWorldSectionHeader(
                colorScheme: colorScheme, section: "22KYDWN", title: title,
                message: subtitle, world: .intelligence
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Optional choices remain local; expansion never sends a request or changes a mode.
struct PromptOptionalSection<Content: View>: View {
    let title: String
    let summary: String
    let accent: Color
    let colorScheme: ColorScheme
    @ViewBuilder var content: () -> Content
    @State private var expanded = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        DisclosureGroup(isExpanded: $expanded) {
            content().padding(.top, 14)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.inter(.subheadline).weight(.semibold)).foregroundStyle(AppColors.text(for: colorScheme))
                Text(summary).font(.inter(.footnote)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(minHeight: 48, alignment: .leading)
        }
        .tint(accent)
        .padding(16)
        .background(AppColors.cardBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(accent.opacity(0.24), lineWidth: 1).allowsHitTesting(false))
        .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: expanded)
    }
}
