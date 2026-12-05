import SwiftUI

/// Counts describe loaded public artist links, not remote totals or search intersections.
struct ArtistVideoCategoryPicker: View {
    @Binding var selection: String
    let videos: [SkydownVideoHubItem]
    let colorScheme: ColorScheme

    private var availableCategories: [VideoCatalogCategory] {
        VideoCatalogCategory.allCases.filter { count($0.rawValue) > 0 }
    }
    private var showsCategoryChoice: Bool {
        availableCategories.count > 1 || !selection.isEmpty
    }
    private var title: String {
        VideoCatalogCategory(rawValue: selection)?.title
            ?? AppLocalized.text("media.catalog.all_categories", fallback: "Alle Kategorien")
    }
    private var selectedCount: Int {
        selection.isEmpty ? videos.count : count(selection)
    }
    private func count(_ category: String) -> Int {
        videos.filter { $0.catalogMetadata.category == category }.count
    }

    var body: some View {
        // All and the sole present category have the same result: do not ask for a choice.
        // Keep an active filter recoverable if its final clip disappears on refresh.
        if showsCategoryChoice {
            Menu {
                Button { selection = "" } label: {
                    Label(AppLocalized.format("music.artist_video_category_picker.all_categories", fallback: "Alle Kategorien (%@)", "\(videos.count)"), systemImage: selection.isEmpty ? "checkmark" : "film")
                }
                ForEach(VideoCatalogCategory.allCases.filter { value in
                    value.rawValue == selection || count(value.rawValue) > 0
                }) { value in
                    Button { selection = value.rawValue } label: {
                        Label("\(value.title) (\(count(value.rawValue)))", systemImage: selection == value.rawValue ? "checkmark" : "film")
                    }
                }
            } label: {
                HStack(spacing: SkydownLayout.stackSpacingCompact) {
                    Image(systemName: "line.3.horizontal.decrease")
                    Text("\(title) (\(selectedCount))").fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down").accessibilityHidden(true)
                }
                .font(AppTypography.buttonLabel)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .padding(.horizontal, SkydownLayout.inlineSurfacePadding)
                .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
                .skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
            }
            .accessibilityLabel(AppLocalized.format("music.artist_video_category_picker.video_category", fallback: "Videokategorie: %@", "\(title)"))
            .accessibilityValue("\(selectedCount) Videos im geladenen Artist-Katalog")
            .accessibilityIdentifier("artist.catalog.category")
        }
    }
}
