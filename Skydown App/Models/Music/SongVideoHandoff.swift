/// Resolves a tap against the current song and clip, never a captured display label.
enum SongVideoHandoff {
    static func resolve(video: SkydownYouTubeVideoItem, track: Track,
                        currentTracks: [Track], songs: [ArtistVideoCatalog.Song]) -> SkydownYouTubeVideoItem? {
        guard let current = currentTrack(track, in: currentTracks) else { return nil }
        return currentVideo(video, in: ArtistVideoCatalog.videos(matchingTrackTitle: current.trackName, in: songs))
    }

    /// A song tap must still identify one exact loaded source before a preview or provider handoff.
    static func currentTrack(_ proposed: Track, in tracks: [Track]) -> Track? {
        let matches = tracks.filter { sameSource($0, proposed) }
        return matches.count == 1 ? matches.first : nil
    }

    static func currentVideo(_ proposed: SkydownYouTubeVideoItem,
                             songs: [ArtistVideoCatalog.Song]) -> SkydownYouTubeVideoItem? {
        currentVideo(proposed, in: songs.flatMap(\.videos))
    }

    private static func currentVideo(_ proposed: SkydownYouTubeVideoItem,
                                     in videos: [SkydownVideoHubItem]) -> SkydownYouTubeVideoItem? {
        let matches = videos.filter { $0.isPublic && $0.id == proposed.id }.compactMap(\.youTubeItem)
        guard matches.count == 1, let current = matches.first,
              current.urlString == proposed.urlString else { return nil }
        return current
    }

    private static func sameSource(_ lhs: Track, _ rhs: Track) -> Bool {
        lhs.trackId == rhs.trackId && lhs.artistId == rhs.artistId
            && lhs.spotifyTrackID == rhs.spotifyTrackID && lhs.spotifyArtistID == rhs.spotifyArtistID
            && audioSource(lhs) == audioSource(rhs)
    }

    private static func audioSource(_ track: Track) -> String {
        track.audioPreviewURL.map { "preview:" + $0.absoluteString } ?? "external:" + (track.externalURL ?? "")
    }
}
