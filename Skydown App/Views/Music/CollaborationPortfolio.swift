import SwiftUI

/// Loaded, explicitly attributed public works only; no title-based identity inference.
struct CollaborationPortfolio: View {
    let works: [SkydownYouTubeVideoItem]
    let colorScheme: ColorScheme
    let onOpen: (String) -> Void
    @State private var expanded = false
    @State private var query = ""
    @State private var limit = 4

    private var uniqueWorks: [SkydownYouTubeVideoItem] {
        var seen = Set<String>()
        return works.filter { item in
            guard let id = skydownYouTubeVideoID(from: item.urlString) else { return false }
            return seen.insert(id).inserted
        }
    }

    private var results: [SkydownYouTubeVideoItem] {
        let tokens = query.split(whereSeparator: \.isWhitespace).map { VideoCatalogQuery.fold(String($0)) }
        return uniqueWorks.filter { work in
            let text = VideoCatalogQuery.fold(work.title + " " + work.subtitle)
            return tokens.allSatisfy { text.contains($0) }
        }
    }

    var body: some View {
        SkydownDisclosureSection(
            title: "\(AppLocalized.text("collaboration.works", fallback: "Linked works")) · \(uniqueWorks.count)",
            systemImage: "square.stack", colorScheme: colorScheme, isExpanded: $expanded
        ) {
            VStack(alignment: .leading, spacing: 10) {
                if uniqueWorks.isEmpty {
                    Text(AppLocalized.text("collaboration.portfolio.pending", fallback: "Linked works will appear here once their credits are confirmed."))
                        .font(AppTypography.bodyCaption)
                } else {
                    SkydownTextInput(title: AppLocalized.text("collaboration.portfolio.search", fallback: "Search works"),
                        text: $query, colorScheme: colorScheme,
                        placeholder: AppLocalized.text("collaboration.portfolio.search", fallback: "Search works"),
                        capitalization: .never)
                    Text("\(AppLocalized.text("video.catalog.results", fallback: "Results")): \(results.count)")
                        .font(AppTypography.bodyCaption)
                    if results.isEmpty {
                        Text(AppLocalized.text("collaboration.portfolio.no_results", fallback: "No matching works. Try another title."))
                            .font(AppTypography.bodyCaption)
                    }
                    ForEach(results.prefix(limit)) { work in
                        PortfolioWorkRow(work: work, colorScheme: colorScheme, onOpen: onOpen)
                    }
                    if results.count > limit {
                        Button(AppLocalized.text("collaboration.portfolio.more", fallback: "Show more works")) { limit += 4 }
                            .frame(minHeight: 48)
                    }
                    if !query.isEmpty {
                        Button(AppLocalized.text("collaboration.portfolio.reset", fallback: "Clear search")) { query = "" }
                            .frame(minHeight: 48)
                    }
                }
            }
            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
        }
        .onChange(of: query) { _, _ in limit = 4 }
        .onChange(of: works) { _, _ in limit = 4 }
        .onChange(of: expanded) { _, newValue in if !newValue { limit = 4 } }
    }
}
