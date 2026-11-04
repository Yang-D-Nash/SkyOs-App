import SwiftUI

/// Counts describe the loaded catalog, not a remote total or intersected search results.
struct VideoCategoryRail: View {
    @Binding var selection: String
    let videos: [SkydownVideoHubItem]
    let colorScheme: ColorScheme
    var onSelect: (() -> Void)? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    private var choices: [(String, String, Int)] {
        var available = [("", AppLocalized.text("video.catalog.all", fallback: "All"), videos.count)] +
        VideoCatalogCategory.allCases.compactMap { category in
            let count = videos.filter { $0.catalogMetadata.category == category.rawValue }.count
            return count > 0 || selection == category.rawValue ? (category.rawValue, category.title, count) : nil
        }
        if !selection.isEmpty, !available.contains(where: { $0.0 == selection }) {
            available.append((selection, selection, 0))
        }
        return available
    }
    var body: some View {
        LazyVGrid(columns: typeSize >= .xxLarge ? [GridItem(.flexible())]
                  : [GridItem(.adaptive(minimum: VideoCategoryChoiceTokens.columnMinimum))],
                  alignment: .leading, spacing: VideoCategoryChoiceTokens.spacing) {
            ForEach(choices, id: \.0) { id, title, count in
                VideoCategoryChoice(title: title, count: count, isSelected: selection == id,
                    colorScheme: colorScheme, onSelect: { selection = id; onSelect?() })
            }
        }
    }
}
