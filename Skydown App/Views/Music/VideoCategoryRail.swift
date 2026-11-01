import SwiftUI

/// Counts describe the loaded catalog, not a remote total or intersected search results.
struct VideoCategoryRail: View {
    @Binding var selection: String
    let videos: [SkydownVideoHubItem]
    let colorScheme: ColorScheme
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var choices: [(String, String, Int)] {
        [("", AppLocalized.text("video.catalog.all", fallback: "All"), videos.count)] +
        VideoCatalogCategory.allCases.compactMap { category in
            let count = videos.filter { $0.catalogMetadata.category == category.rawValue }.count
            return count > 0 || selection == category.rawValue ? (category.rawValue, category.title, count) : nil
        }
    }
    var body: some View {
        LazyVGrid(columns: typeSize.isAccessibilitySize ? [GridItem(.flexible())]
                  : [GridItem(.adaptive(minimum: 145))], alignment: .leading, spacing: 8) {
            ForEach(choices, id: \.0) { id, title, count in
                Button { selection = id } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark").frame(width: 16)
                            .opacity(selection == id ? 1 : 0).accessibilityHidden(true)
                        Text(title).fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        Text("\(count)").monospacedDigit()
                    }
                    .font(AppTypography.buttonLabel)
                    .padding(.horizontal, 12).frame(minHeight: SkydownLayout.minimumTouchTarget)
                    .foregroundStyle(selection == id ? AppColors.text(for: colorScheme) : AppColors.secondaryText(for: colorScheme))
                    .background(AppColors.accentMystic(for: colorScheme).opacity(selection == id ? 0.18 : 0.04),
                                in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(
                        AppColors.accentMystic(for: colorScheme).opacity(selection == id ? 0.65 : 0.12), lineWidth: 1))
                }.buttonStyle(SkydownTactileButtonStyle())
                .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: selection == id)
                .accessibilityAddTraits(selection == id ? .isSelected : [])
            }
        }
    }
}
