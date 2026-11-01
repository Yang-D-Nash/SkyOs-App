import SwiftUI

struct OrdersSectionCard<Content: View>: View {
    let title: String
    let colorScheme: ColorScheme
    @ViewBuilder let content: Content

    var body: some View {
        SkydownSectionCard(title: title, colorScheme: colorScheme) { content }
    }
}

struct OrderMetaBlock: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let label: String
    let value: String
    let colorScheme: ColorScheme

    var body: some View {
        SkydownActionGroup(spacing: SkydownLayout.stackSpacingPill) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            Text(value)
                .font(.subheadline)
                .foregroundColor(AppColors.text(for: colorScheme))
                .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: typeSize.isAccessibilitySize ? .leading : .trailing)
                .textSelection(.enabled)
        }
        .padding(.vertical, 3)
    }
}

struct OrdersBadge: View {
    let text: String
    let colorScheme: ColorScheme

    var body: some View {
        SkydownStatusBadge(text: text, colorScheme: colorScheme)
    }
}
