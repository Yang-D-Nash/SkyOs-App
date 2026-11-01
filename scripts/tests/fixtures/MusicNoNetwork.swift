import Foundation

// Only the transport/UI types are fixtures. The actual MusicViewModel, Track,
// queued-presentation helper and artist search are compiled by the local runner.
// Keep this API aligned with Services/Music/MusicServicing.swift.
protocol MusicServicing {
    var isConnected: Bool { get }
    var debugConfigurationDescription: String { get }
    var lastAuthorizationURLString: String? { get }
    func connect() async throws
    func disconnect()
    func fetchTracks(for artist: String) async throws -> [Track]
}

enum ToastStyle { case success, error, warning, info }

// Resolves the production initializer's default expression without importing
// provider/OS authorization code. Any accidental default use fails closed.
final class SpotifyMusicService: MusicServicing {
    init() { fatalError("Default Spotify service is forbidden in memory-only checks") }
    var isConnected: Bool { false }
    var debugConfigurationDescription: String { "No-network fixture" }
    var lastAuthorizationURLString: String? { nil }
    func connect() async throws { fatalError("Spotify authorization is forbidden") }
    func disconnect() { fatalError("Spotify disconnect is not part of this fixture") }
    func fetchTracks(for artist: String) async throws -> [Track] { fatalError("Network is forbidden") }
}
