/// Motion presentation only: no player SDK, feature state, progress estimation or IO.
struct SkydownLottiePlaybackPolicy {
    enum Action: Equatable { case play, pause, rest }
    private(set) var finiteConsumed = false

    mutating func decide(repeats: Bool, active: Bool, visible: Bool,
                         foreground: Bool, suppressed: Bool) -> Action {
        // Hidden/background artwork preserves its playback phase and is not consumed.
        guard visible && foreground else { return .pause }
        if !active || suppressed {
            if !repeats { finiteConsumed = true }
            return .rest
        }
        return !repeats && finiteConsumed ? .rest : .play
    }

    mutating func completed(repeats: Bool) {
        if !repeats { finiteConsumed = true }
    }
}
