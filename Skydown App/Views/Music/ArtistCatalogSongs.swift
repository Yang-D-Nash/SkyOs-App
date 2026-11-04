import SwiftUI

/// Song-state presentation only; loading/error truth, focus and row callbacks come from the feature.
struct ArtistCatalogSongs<Focus: View, Rows: View>: View {
    let isLoading: Bool
    let failed: Bool
    let isEmpty: Bool
    let colorScheme: ColorScheme
    let onRetry: () -> Void
    let focus: Focus
    let rows: Rows

    init(isLoading: Bool, failed: Bool, isEmpty: Bool, colorScheme: ColorScheme,
         onRetry: @escaping () -> Void, @ViewBuilder focus: () -> Focus, @ViewBuilder rows: () -> Rows) {
        self.isLoading = isLoading; self.failed = failed; self.isEmpty = isEmpty
        self.colorScheme = colorScheme; self.onRetry = onRetry
        self.focus = focus(); self.rows = rows()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
            if isLoading {
                SkydownStatePanel(title: AppLocalized.text("artist.workspace.loading.title", fallback: "Loading songs"),
                    message: AppLocalized.text("artist.workspace.loading.body", fallback: "Loading the song selection. Nothing starts playing."),
                    colorScheme: colorScheme, isLoading: true)
            } else if failed {
                SkydownStatePanel(title: AppLocalized.text("artist.workspace.error.title", fallback: "Songs could not be loaded"),
                    message: AppLocalized.text("artist.workspace.error.body", fallback: "Check your connection and reload songs. Videos remain available separately."),
                    colorScheme: colorScheme, actionTitle: AppLocalized.text("artist.catalog.retry", fallback: "Reload"),
                    action: onRetry, tone: .error)
            } else if isEmpty {
                SkydownStatePanel(title: AppLocalized.text("artist.workspace.empty.title", fallback: "No songs yet"),
                    message: AppLocalized.text("artist.workspace.empty.body", fallback: "No songs are currently loaded here. Related videos remain available separately."),
                    colorScheme: colorScheme, systemImage: "music.note")
            } else {
                focus
                rows
            }
        }
        .accessibilityIdentifier("artist.catalog.songs")
    }
}
