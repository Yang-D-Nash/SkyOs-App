import Foundation

// DTO seams only. The runner uses the actual song matching and handoff policy;
// this fixture does not claim to test YouTube parsing or real AVPlayer seeking.
struct SkydownYouTubeVideoItem: Equatable {
    let id: String
    let title: String
    let subtitle: String
    let urlString: String
}
struct SkydownVideoHubItem {
    let id: String
    let title: String
    let projectName = "Memory"
    let notes = ""
    let isPublic: Bool
    let createdAt = Date.distantPast
    let catalogMetadata: VideoCatalogMetadata
    let url: String
    var youTubeItem: SkydownYouTubeVideoItem? {
        .init(id: id, title: title, subtitle: "Memory", urlString: url)
    }
}
enum AppLocalized {
    static func text(_ key: String, fallback: String) -> String { fallback }
}

@main
private struct NativeVideoPolicyChecks {
    static var assertions = 0
    static func check(_ value: @autoclosure () -> Bool, _ message: String = "") {
        assertions += 1
        precondition(value(), message)
    }
    static let source = NativeVideoPlaybackPolicy.Identity(id: "video", sourceURL: "https://memory.invalid/a.mp4")
    static func track(title: String = "Release", preview: String? = "https://memory.invalid/audio.m4a",
                      provider: String = "spotify-a", artist: String = "Artist",
                      external: String = "https://memory.invalid/song") -> Track {
        .init(trackId: 7, artistId: 9, spotifyArtistID: "artist-a", spotifyTrackID: provider,
              artistName: artist, trackName: title, collectionName: nil, artworkUrl100: nil,
              previewUrl: preview, externalURL: external, wrapperType: nil, releaseDate: nil)
    }
    static func clip(id: String = "clip", title: String = "Release", url: String = "https://memory.invalid/clip",
                     publicVideo: Bool = true) -> SkydownVideoHubItem {
        .init(id: id, title: title, isPublic: publicVideo,
              catalogMetadata: .init(format: "videos", songTitle: title, songID: "release"), url: url)
    }
    static func songs(_ clips: [SkydownVideoHubItem], title: String = "Release") -> [ArtistVideoCatalog.Song] {
        [.init(id: "release", title: title, videos: clips)]
    }
    static func main() {
        var policy = NativeVideoPlaybackPolicy()
        check(policy.prepare(source, hasTransport: false) == .replace)
        let first = policy.beginPlayback()!
        policy.recordPosition(7)
        check(policy.prepare(source, hasTransport: true) == .retain, "Metadata refresh must not replace native transport")
        check(policy.accepts(first))
        policy.pause()
        check(!policy.accepts(first))
        check(!policy.ended(first) && !policy.fail(first), "Old callbacks cannot affect paused intent")
        let resumed = policy.beginPlayback()!
        check(resumed.startPosition == nil, "Healthy retained transport resumes itself, not a synthetic seek")
        check(policy.lastKnownPosition == 7)

        check(policy.fail(resumed))
        check(policy.prepare(source, hasTransport: false) == .retain, "Metadata cannot retry a failed source")
        check(policy.beginPlayback() == nil)
        check(policy.prepare(source, hasTransport: false, explicitRetry: true) == .replace)
        let restore = policy.beginPlayback(recreated: true)!
        check(restore.startPosition == 7)
        check(!policy.finishSeek(restore, finished: false))
        policy.recordPosition(0)
        policy.pause()
        check(policy.lastKnownPosition == 7 && policy.pendingStartPosition == 7, "Cancelled seek cannot capture unsettled native zero")
        let retry = policy.beginPlayback()!
        check(retry.startPosition == 7)
        let manual = policy.beginSeek(to: 3)!
        check(!policy.accepts(retry), "Manual seeking retires queued restore completion")
        check(!policy.finishSeek(retry, finished: false))
        check(policy.finishSeek(manual, finished: true))
        policy.recordPosition(3)
        check(policy.lastKnownPosition == 3 && policy.pendingStartPosition == nil)
        check(policy.ended(manual))
        let replay = policy.beginPlayback()!
        check(replay.restartAtBeginning && replay.startPosition == 0, "Natural end replays only on an explicit new Play")
        check(policy.finishSeek(replay, finished: true))
        policy.recordPosition(0)
        policy.recordPosition(.nan); policy.recordPosition(.infinity); policy.recordPosition(-1)
        check(policy.lastKnownPosition == 0)

        let changedURL = NativeVideoPlaybackPolicy.Identity(id: source.id, sourceURL: "https://memory.invalid/b.mp4")
        check(policy.prepare(changedURL, hasTransport: true) == .replace)
        check(policy.lastKnownPosition == nil && !policy.accepts(replay))
        policy.recordPosition(9)
        policy.clear()
        check(policy.prepare(source, hasTransport: false) == .replace)
        check(policy.beginPlayback(recreated: true)!.startPosition == nil, "Reset or A→B→A has no historical restore")
        policy.recordPosition(11)
        check(policy.prepare(source, hasTransport: false) == .retain)
        check(policy.prepare(source, hasTransport: false, explicitRetry: true) == .replace)
        check(policy.beginPlayback(recreated: true)!.startPosition == 11, "Eviction retains only the current exact checkpoint")
        policy.clear()
        check(policy.prepare(source, hasTransport: false) == .replace)
        policy.recordPosition(6)
        policy.recordPosition(0, failingTransport: true)
        check(policy.lastKnownPosition == 6)
        let otherID = NativeVideoPlaybackPolicy.Identity(id: "another", sourceURL: source.sourceURL)
        check(policy.prepare(otherID, hasTransport: true) == .replace && policy.lastKnownPosition == nil)

        let originalTrack = track()
        let refreshedTrack = track(title: "Refreshed title", artist: "Refreshed artist label")
        check(SongVideoHandoff.currentTrack(originalTrack, in: [refreshedTrack])?.trackName == refreshedTrack.trackName,
            "Current source returns fresh metadata, not the captured title")
        check(SongVideoHandoff.currentTrack(originalTrack, in: []) == nil)
        check(SongVideoHandoff.currentTrack(originalTrack, in: [originalTrack, originalTrack]) == nil)
        check(SongVideoHandoff.currentTrack(originalTrack, in: [track(preview: "https://memory.invalid/changed.m4a")]) == nil)
        check(SongVideoHandoff.currentTrack(originalTrack, in: [track(provider: "other-provider")]) == nil)
        let externalTrack = track(preview: nil)
        check(SongVideoHandoff.currentTrack(externalTrack,
            in: [track(preview: nil, external: "https://memory.invalid/changed-original")]) == nil)
        check(SongVideoHandoff.currentTrack(originalTrack,
            in: [track(external: "https://memory.invalid/new-provider-page")])?.externalURL == "https://memory.invalid/new-provider-page")
        let originalClip = clip()
        let proposed = originalClip.youTubeItem!
        check(SongVideoHandoff.resolve(video: proposed, track: originalTrack,
            currentTracks: [originalTrack], songs: songs([originalClip])) == proposed)
        check(SongVideoHandoff.resolve(video: proposed, track: originalTrack,
            currentTracks: [], songs: songs([originalClip])) == nil, "Removed track does not select a fallback song")
        check(SongVideoHandoff.resolve(video: proposed, track: originalTrack,
            currentTracks: [track(preview: "https://memory.invalid/changed.m4a")], songs: songs([originalClip])) == nil)
        check(SongVideoHandoff.resolve(video: proposed, track: originalTrack,
            currentTracks: [track(provider: "spotify-b")], songs: songs([originalClip])) == nil)
        check(SongVideoHandoff.resolve(video: proposed, track: originalTrack,
            currentTracks: [originalTrack, originalTrack], songs: songs([originalClip])) == nil)
        let renamedTrack = track(title: "New Release", artist: "Renamed Artist")
        let renamedClip = clip(title: "New Release")
        check(SongVideoHandoff.resolve(video: proposed, track: originalTrack, currentTracks: [renamedTrack],
            songs: songs([renamedClip], title: "New Release")) == renamedClip.youTubeItem,
            "Metadata-only changes use the fresh actual track title, not the captured one")
        check(SongVideoHandoff.resolve(video: proposed, track: originalTrack, currentTracks: [renamedTrack],
            songs: songs([originalClip])) == nil, "Changed release matching cannot silently play an old clip")
        check(SongVideoHandoff.currentVideo(proposed, songs: songs([])) == nil)
        check(SongVideoHandoff.currentVideo(proposed, songs: songs([clip(url: "https://memory.invalid/replaced")])) == nil)
        check(SongVideoHandoff.currentVideo(proposed, songs: songs([clip(publicVideo: false)])) == nil)
        check(SongVideoHandoff.currentVideo(proposed, songs: songs([originalClip, originalClip])) == nil)
        print("PASS NativeVideoPlaybackPolicy + SongVideoHandoff/current loaded sources: \(assertions) assertions; no AVPlayer or provider IO")
    }
}
