import SwiftUI

enum VideoCategoryChoiceTokens {
    static let columnMinimum: CGFloat = 145
    static let spacing: CGFloat = 8
    static let minimumHeight: CGFloat = 48
    static let radius: CGFloat = 12
    static let horizontalInset: CGFloat = 12
    static let verticalInset: CGFloat = 10
    static let symbolSlot: CGFloat = 16
}

/// A category selection, not playback or a count of remote search results.
struct VideoCategoryChoice: View {
    let title: String
    let count: Int
    let isSelected: Bool
    let colorScheme: ColorScheme
    let onSelect: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let accent = SkydownAtmosphereWorld.video.palette(for: colorScheme).key
        Button(action: onSelect) {
            HStack(spacing: VideoCategoryChoiceTokens.spacing) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .frame(width: VideoCategoryChoiceTokens.symbolSlot).accessibilityHidden(true)
                Text(title).font(AppTypography.buttonLabel).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Text("\(count)").font(AppTypography.bodyCaption).monospacedDigit().accessibilityHidden(true)
            }
            .foregroundStyle(AppColors.text(for: colorScheme))
            .padding(.horizontal, VideoCategoryChoiceTokens.horizontalInset)
            .padding(.vertical, VideoCategoryChoiceTokens.verticalInset)
            .frame(maxWidth: .infinity, minHeight: VideoCategoryChoiceTokens.minimumHeight, alignment: .leading)
            .background(accent.opacity(isSelected ? 0.14 : 0.025),
                in: RoundedRectangle(cornerRadius: VideoCategoryChoiceTokens.radius))
            .overlay(RoundedRectangle(cornerRadius: VideoCategoryChoiceTokens.radius)
                .stroke(accent.opacity(isSelected || contrast == .increased ? 0.8 : 0.18),
                    lineWidth: contrast == .increased ? 2 : 1))
            .contentShape(RoundedRectangle(cornerRadius: VideoCategoryChoiceTokens.radius))
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: isSelected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(String(format: AppLocalized.text("video.catalog.category_count",
            fallback: "%d in the loaded catalog"), count))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
