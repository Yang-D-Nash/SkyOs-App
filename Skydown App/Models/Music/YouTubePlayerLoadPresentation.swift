/// Actual transport flags determine presentation only; Ready never means that playback started.
enum YouTubePlayerLoadPresentation: Equatable {
    case loading, slow, failed, ready
    static func resolve(loading: Bool, slow: Bool, failed: Bool) -> Self {
        if failed { return .failed }
        if !loading { return .ready }
        return slow ? .slow : .loading
    }
    var showsRecovery: Bool { self == .failed || self == .slow }
}
