import SwiftUI

/// A request is bound to an address, never re-resolved to a replacement by its old name.
struct ArtistMediaDestinationView: View {
    let handoff: ArtistMediaHandoff
    let sourceSnapshot: ArtistVideoCatalogSnapshot
    let onRetrySource: () -> Void
    @ObservedObject var authManager: AuthManager
    @ObservedObject var store: ArtistPagesStore
    let onClose: () -> Void
    @EnvironmentObject private var music: MusicPreviewSession
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Group {
            if let page = handoff.target(in: store.pages) {
                ArtistPageView(authManager: authManager, store: store, brand: page.brand,
                    artistName: page.artistName, onBack: onClose,
                    boundPageID: page.id, allowsHeroAutoplay: false,
                    sourceSnapshot: sourceSnapshot, onRetrySource: onRetrySource)
            } else {
                NavigationStack {
                    SkydownStatePanel(
                        title: AppLocalized.text("artist.media.unavailable.title", fallback: "Artist unavailable"),
                        message: AppLocalized.text("artist.media.unavailable.body", fallback: "The artist page is unavailable in the loaded catalog. Your video search is unchanged."),
                        colorScheme: colorScheme, systemImage: "person.crop.circle.badge.exclamationmark",
                        actionTitle: AppLocalized.text("artist.media.back_to_videos", fallback: "Back to videos"), action: onClose)
                        .padding(SkydownLayout.screenHorizontalPadding)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(SkydownScreenBackground(colorScheme: colorScheme, world: .music))
                }
            }
        }
        .onChange(of: handoff.target(in: store.pages) == nil, initial: true) { _, missing in
            if missing { music.pause() }
        }
    }
}
