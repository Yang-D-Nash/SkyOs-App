import Foundation

/// Exact provider destinations for the artist focus, never a search or an artist-page substitute.
enum ArtistCatalogFocusSource {
    static func originalURL(_ track: Track) -> URL? {
        if let raw = track.externalURL?.trimmingCharacters(in: .whitespacesAndNewlines), let url = URL(string: raw),
           url.scheme?.lowercased() == "https", let host = url.host, !host.isEmpty,
           url.user == nil, url.password == nil { return url }
        if let id = track.spotifyTrackID?.trimmingCharacters(in: .whitespacesAndNewlines), id.count == 22,
           id.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }) {
            return URL(string: "https://open.spotify.com/track/\(id)")
        }
        return nil
    }

    /// Existing focus UI validates its displayed external URL; callbacks still resolve the actual source.
    static func presentation(_ track: Track) -> Track {
        Track(trackId: track.trackId, artistId: track.artistId, spotifyArtistID: track.spotifyArtistID,
            spotifyTrackID: track.spotifyTrackID, artistName: track.artistName, trackName: track.trackName,
            collectionName: track.collectionName, artworkUrl100: track.artworkUrl100,
            previewUrl: track.previewUrl, externalURL: originalURL(track)?.absoluteString,
            wrapperType: track.wrapperType, releaseDate: track.releaseDate)
    }
}
