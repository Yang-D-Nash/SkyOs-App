import SwiftUI

/// Existing music callers retain local state; artist workspaces can supply their retained binding.
struct ArtistVideoCatalogSection: View {
    let artistPageID: String
    @ObservedObject var model: ArtistVideoCatalogViewModel
    var artistName: String = ""
    var onOpenVideo: (() -> Void)? = nil
    var onRetry: (() -> Void)? = nil
    var isContextCurrent: () -> Bool = { true }
    var presentation: Binding<ArtistVideoCatalogPresentation>? = nil
    @State private var localPresentation = ArtistVideoCatalogPresentation()

    var body: some View {
        ArtistVideoCatalogContent(artistPageID: artistPageID, model: model, artistName: artistName,
            onOpenVideo: onOpenVideo, onRetry: onRetry, isContextCurrent: isContextCurrent,
            presentation: presentation ?? $localPresentation)
    }
}
