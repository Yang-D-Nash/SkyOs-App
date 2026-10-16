import SwiftUI

struct ProfileUploadStatusCard: View {
    let title: String
    let detail: String
    let colorScheme: ColorScheme

    var body: some View {
        SkydownStatePanel(
            title: title,
            message: detail,
            colorScheme: colorScheme,
            isLoading: true
        )
    }
}

struct ProfileMetricCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    let value: String
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundColor(AppColors.text(for: colorScheme))
                .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(AppColors.cardBackground(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
    }
}

struct ProfileHistoryRow: View {
    let title: String
    let value: String
    let colorScheme: ColorScheme

    var body: some View {
        SkydownActionGroup {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
            Spacer()
            Text(value)
                .font(.footnote.weight(.bold))
                .foregroundColor(AppColors.text(for: colorScheme))
        }
        .padding(.vertical, 4)
    }
}
