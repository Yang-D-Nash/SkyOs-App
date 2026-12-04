import Foundation
import Combine

@MainActor
class MusicViewModel: ObservableObject {
    @Published var tracks: [Track] = []
    @Published var isSpotifyConnected = false
    @Published var isConnectingSpotify = false
    @Published var isLoadingTracks = false

    // Toast
    @Published var toastMessage = ""
    @Published var showToast = false
    @Published var toastStyle: ToastStyle = .info
    private let musicService: MusicServicing

    init(musicService: MusicServicing = SpotifyMusicService()) {
        self.musicService = musicService
        self.isSpotifyConnected = musicService.isConnected
    }

    func connectSpotify() async {
        isConnectingSpotify = true
        do {
            try await musicService.connect()
            isSpotifyConnected = musicService.isConnected
            showUserToast("Spotify ist bereit. Du kannst nahtlos weiterhören.", style: .success)
        } catch {
            showUserToast(
                "Spotify ist gerade nicht erreichbar. Bitte etwas später erneut versuchen.",
                style: .info
            )
        }
        isConnectingSpotify = false
    }

    func disconnectSpotify() {
        musicService.disconnect()
        isSpotifyConnected = false
        showUserToast("Spotify wurde pausiert. Dein Music-Flow bleibt aktiv.", style: .info)
    }

    func fetchTracks(for artist: String) async {
        let identity = UUID()
        tracksRequestID = identity
        isSpotifyConnected = musicService.isConnected
        isLoadingTracks = true
        tracks = []
        defer { if tracksRequestID == identity { isLoadingTracks = false } }
        guard !artist.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        do {
            let filteredTracks = try await musicService.fetchTracks(for: artist)
            guard tracksRequestID == identity, !Task.isCancelled else { return }
            tracks = filteredTracks

            // Erfolgreiches Laden meldet sich nicht per Toast (Premium-Audit 04.12.); nur Leere und Fehler.
            if filteredTracks.isEmpty {
                showUserToast("Für \(artist) sind gerade noch keine Tracks im Fokus.", style: .info)
            }

        } catch {
            guard tracksRequestID == identity, !Task.isCancelled else { return }
            showUserToast("Tracks sind gerade nicht erreichbar. Versuche es in einem Moment erneut.", style: .error)
            tracks = []
        }

    }

    private var tracksRequestID = UUID()

    private func showUserToast(_ message: String, style: ToastStyle) {
        toastMessage = message
        toastStyle = style
        showToast = true
    }
}
