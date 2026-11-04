import Foundation

// Only the public Home DTO is replaced. The wrapper, native owner and activity policies are production sources.
struct FeaturedHomeVideo {
    let id: String
    let nativePlaybackURLString: String
}

@main @MainActor struct HomeNativeFocusChecks {
    private static var checks = 0
    private static func expect(_ value: @autoclosure () -> Bool, _ message: String) {
        precondition(value(), message); checks += 1
    }
    static func main() async {
        let coordinator = SkydownMediaPlaybackCoordinator.shared
        coordinator.setForeground(true)
        let home = HomeInlineVideoPlaybackManager()
        let video = FeaturedHomeVideo(id: "home", nativePlaybackURLString: "https://example.invalid/home.mp4")
        home.prepare(video: video)
        expect(home.currentVideoID == video.id && !home.isPlaying && home.player.playCount == 0, "Home metadata load never plays")
        home.togglePlayback(for: video)
        let item = home.player.currentItem
        home.player.sampledSeconds = 7
        coordinator.setForeground(false)
        expect(!home.isPlaying && !home.player.isPlaying, "Inactive revokes and pauses the actual shared Home owner")
        expect(home.player.currentItem === item && home.player.sampledSeconds == 7 && home.player.seeks.isEmpty,
            "Home interruption retains the same item/position, not an automatic reset to zero")
        let plays = home.player.playCount
        home.togglePlayback(for: video)
        expect(home.player.playCount == plays && !home.isPlaying, "Hidden Home play request is rejected")
        coordinator.setForeground(true)
        expect(home.player.playCount == plays && !home.isPlaying, "Foreground permission alone never resumes Home")
        home.togglePlayback(for: video)
        expect(home.isPlaying && home.player.currentItem === item && home.player.sampledSeconds == 7,
            "Explicit Home resume reuses current item/position")
        home.stop(); home.prepare(video: video)
        expect(!home.isPlaying && home.player.sampledSeconds == 7, "Route return keeps Home paused at its position")
        let replacement = FeaturedHomeVideo(id: "home", nativePlaybackURLString: "https://example.invalid/replaced.mp4")
        home.togglePlayback(for: replacement)
        expect(home.player.currentItem !== item && home.player.sampledSeconds == 0, "Same-ID changed source starts independently at zero")
        home.stop(); home.prepare(video: nil)
        expect(home.currentVideoID == nil && home.player.currentItem == nil, "Explicit missing content clears the Home source")
        print("Home native focus: \(checks) assertions against actual Home wrapper/native owner with memory AV ports, no SDK player/network.")
    }
}
