import SwiftUI

@main struct MusicRelatedBindingChecks {
    static func main() {
        var state = ArtistVideoCatalogPresentation()
        state.enter(artistPageID: "artist-a")
        state.search = "live"
        let parent = Binding(get: { state }, set: { state = $0 })
        let songs = parent.relatedWindow(for: "song:work")
        let tracks = parent.relatedWindow(for: "track:work")
        var window = songs.wrappedValue
        window.toggle(total: 9, selectedIndex: 7)
        songs.wrappedValue = window
        precondition(state.relatedWindows["song:work"]?.expanded == true)
        precondition(songs.wrappedValue.currentPage(total: 9) == 2)
        precondition(!tracks.wrappedValue.expanded)
        precondition(state.search == "live")
        state.resetFilters()
        precondition(songs.wrappedValue.expanded && songs.wrappedValue.currentPage(total: 9) == 2)
        var other = tracks.wrappedValue; other.toggle(total: 5, selectedIndex: nil); tracks.wrappedValue = other
        precondition(tracks.wrappedValue.expanded && songs.wrappedValue.currentPage(total: 9) == 2)
        state.enter(artistPageID: "artist-a")
        precondition(songs.wrappedValue.expanded && tracks.wrappedValue.expanded)
        state.enter(artistPageID: "artist-b")
        precondition(!songs.wrappedValue.expanded && !tracks.wrappedValue.expanded)
        print("Actual SwiftUI related-window Binding: 8 assertions passed. In-memory values only, no view, accounts, player or server.")
    }
}
