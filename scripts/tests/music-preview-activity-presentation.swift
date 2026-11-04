// Compiles the production presentation policy without SwiftUI, Lottie, players or IO.
@main struct MusicPreviewActivityPresentationChecks {
    typealias Activity = MusicPreviewActivityPresentation

    static func main() {
        let expected: [Activity] = [.idle, .failed, .paused, .failed, .idle, .failed, .paused, .failed,
                                   .pending, .failed, .paused, .failed, .signal, .failed, .paused, .failed]
        for (flags, value) in expected.enumerated() {
            precondition(Activity.resolve(requested: flags & 8 != 0, playing: flags & 4 != 0,
                paused: flags & 2 != 0, failed: flags & 1 != 0) == value, "flags=\(flags)")
        }
        let sequence: [Activity] = [
            .resolve(requested: false, playing: false, paused: false, failed: false),
            .resolve(requested: true, playing: false, paused: false, failed: false),
            .resolve(requested: true, playing: true, paused: false, failed: false),
            .resolve(requested: true, playing: false, paused: false, failed: false),
            .resolve(requested: false, playing: false, paused: true, failed: false),
            .resolve(requested: false, playing: false, paused: false, failed: true),
            .resolve(requested: true, playing: false, paused: false, failed: false),
        ]
        precondition(sequence == [.idle, .pending, .signal, .pending, .paused, .failed, .pending])
        for activity in expected {
            precondition(activity.actionSymbol(hasPreview: false, hasOriginal: true) == "arrow.up.right.square")
            precondition(activity.actionSymbol(hasPreview: false, hasOriginal: false) == "music.note")
        }
        precondition(Activity.failed.actionSymbol(hasPreview: true, hasOriginal: false) == "arrow.clockwise")
        precondition(Activity.pending.actionSymbol(hasPreview: true, hasOriginal: false) == "pause.fill")
        precondition(Activity.signal.actionSymbol(hasPreview: true, hasOriginal: false) == "pause.fill")
        precondition(Activity.paused.actionSymbol(hasPreview: true, hasOriginal: false) == "play.fill")
        precondition(Activity.idle.actionSymbol(hasPreview: true, hasOriginal: false) == "play.fill")
        print("Music activity presentation: 16 truth-table cases, 7-state sequence and action symbols passed. No native renderer/player or visual acceptance.")
    }
}
