import Foundation
import Combine

/// Screen-owned request identity prevents late responses from replacing a newer artist.
@MainActor
final class ArtistPageTracksViewModel: ObservableObject {
    @Published private(set) var tracks: [Track] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var settledArtist: String?
    private let service: MusicServicing
    private var requestID = UUID()

    init(service: MusicServicing = SpotifyMusicService()) {
        self.service = service
    }

    func hasSettled(for artist: String) -> Bool {
        settledArtist == artist.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func loadTracks(for artist: String) async {
        let identity = UUID()
        requestID = identity
        let name = artist.trimmingCharacters(in: .whitespacesAndNewlines)
        tracks = []
        errorMessage = nil
        settledArtist = nil
        isLoading = !name.isEmpty
        guard !name.isEmpty else { settledArtist = name; return }
        defer {
            if requestID == identity {
                isLoading = false
                if !Task.isCancelled { settledArtist = name }
            }
        }
        do {
            let result = try await service.fetchTracks(for: name)
            guard requestID == identity, !Task.isCancelled else { return }
            tracks = result
        } catch {
            guard requestID == identity, !Task.isCancelled else { return }
            errorMessage = "Songs für \(name) konnten gerade nicht geladen werden."
        }
    }
}
