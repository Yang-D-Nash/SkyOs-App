// Actual production policy, without UIKit, SwiftUI, Lottie, clocks or IO.
@main struct LottiePlaybackPolicyChecks {
    typealias Policy = SkydownLottiePlaybackPolicy
    static func expect(_ policy: inout Policy, _ action: Policy.Action, repeats: Bool = false,
                       active: Bool = true, visible: Bool = true, foreground: Bool = true,
                       suppressed: Bool = false) {
        precondition(policy.decide(repeats: repeats, active: active, visible: visible,
            foreground: foreground, suppressed: suppressed) == action)
    }

    static func main() {
        var finite = Policy()
        expect(&finite, .play)
        finite.completed(repeats: false)
        expect(&finite, .rest)
        expect(&finite, .pause, visible: false)
        expect(&finite, .rest)

        var staticFinite = Policy()
        expect(&staticFinite, .rest, suppressed: true)
        precondition(staticFinite.finiteConsumed)
        expect(&staticFinite, .rest) // Reduce Motion/low power removed: no surprise replay.

        var hidden = Policy()
        expect(&hidden, .pause, visible: false, suppressed: true)
        expect(&hidden, .pause, foreground: false, suppressed: true)
        precondition(!hidden.finiteConsumed)
        expect(&hidden, .play)
        expect(&hidden, .pause, foreground: false)
        expect(&hidden, .play) // Visibility-only pauses do not consume a finite reveal.

        var inactive = Policy()
        expect(&inactive, .rest, active: false)
        expect(&inactive, .rest)

        var loop = Policy()
        expect(&loop, .play, repeats: true)
        expect(&loop, .rest, repeats: true, suppressed: true)
        expect(&loop, .pause, repeats: true, foreground: false, suppressed: true)
        expect(&loop, .play, repeats: true)
        loop.completed(repeats: true)
        precondition(!loop.finiteConsumed)
        expect(&loop, .play, repeats: true)
        expect(&loop, .rest, repeats: true, active: false)
        expect(&loop, .play, repeats: true)

        var newCue = Policy()
        expect(&newCue, .play) // Cue identity resets its own finite-consumed lifetime.

        var checked = 0
        for repeats in [false, true] {
            for completed in [false, true] {
                for active in [false, true] {
                    for visible in [false, true] {
                        for foreground in [false, true] {
                            for suppressed in [false, true] {
                                var policy = Policy()
                                if completed { policy.completed(repeats: repeats) }
                                let consumed = !repeats && (completed || (visible && foreground && (!active || suppressed)))
                                let action: Policy.Action = !visible || !foreground ? .pause
                                    : (!active || suppressed || consumed) ? .rest : .play
                                expect(&policy, action, repeats: repeats, active: active, visible: visible,
                                    foreground: foreground, suppressed: suppressed)
                                precondition(policy.finiteConsumed == consumed)
                                checked += 1
                            }
                        }
                    }
                }
            }
        }
        precondition(checked == 64)
        print("Lottie production motion policy: 64 truth-table cases and finite/loop lifecycle sequences passed. No native renderer, progress-phase, resource or GPU acceptance.")
    }
}
