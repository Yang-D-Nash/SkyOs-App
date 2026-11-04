/// Pure presentation priority for verified media-session flags; never changes playback state.
enum MusicPreviewActivityPresentation: Equatable {
    case failed, paused, signal, pending, idle

    static func resolve(requested: Bool, playing: Bool, paused: Bool, failed: Bool) -> Self {
        if failed { return .failed }
        if paused { return .paused }
        if requested { return playing ? .signal : .pending }
        return .idle
    }

    func actionSymbol(hasPreview: Bool, hasOriginal: Bool) -> String {
        guard hasPreview else { return hasOriginal ? "arrow.up.right.square" : "music.note" }
        switch self {
        case .failed: return "arrow.clockwise"
        case .signal, .pending: return "pause.fill"
        case .paused, .idle: return "play.fill"
        }
    }
}
