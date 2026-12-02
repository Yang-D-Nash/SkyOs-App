import SwiftUI

/// Presentation bindings only; the Artist/session owner retains these above conditional panes.
extension Binding where Value == ArtistVideoCatalogPresentation {
    func relatedWindow(for key: String) -> Binding<MusicRelatedVideoWindow> {
        Binding<MusicRelatedVideoWindow>(
            get: { wrappedValue.relatedWindows[key] ?? .init() },
            set: { wrappedValue.relatedWindows[key] = $0 }
        )
    }
}
