/// Home highlights prioritize available content before a time-of-day preference.
enum HomeMediaPriority: Equatable {
    case music, video

    static func choose(hasTrack: Bool, hasVideo: Bool, hour: Int) -> HomeMediaPriority {
        if hasVideo && !hasTrack { return .video }
        if hasTrack && !hasVideo { return .music }
        if !hasTrack && !hasVideo { return .music }
        return hour < 12 ? .music : .video
    }
}
