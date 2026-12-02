import SwiftUI

struct OrderMetaBlock: View {
    let label: String
    let value: String
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Text(label)
                .font(AppTypography.bodyCaption)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            Text(value)
                .font(AppTypography.body)
                .foregroundColor(AppColors.text(for: colorScheme))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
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
