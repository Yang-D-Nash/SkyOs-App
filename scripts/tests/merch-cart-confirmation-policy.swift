// Actual presentation policies only: no SwiftUI, Lottie SDK, storage, accounts or network.
@main struct MerchCartConfirmationPolicyChecks {
    static func main() {
        var restored = MerchCartConfirmationPolicy()
        restored.appear(isAdded: true)
        precondition(!restored.allowsAnimation(isAdded: true))
        restored.observe(isAdded: true)
        precondition(!restored.allowsAnimation(isAdded: true))

        var gate = MerchCartConfirmationPolicy()
        gate.appear(isAdded: false)
        precondition(!gate.allowsAnimation(isAdded: false))
        gate.observe(isAdded: true) // Idle → Added, without an observed Adding frame.
        precondition(gate.allowsAnimation(isAdded: true))
        var player = SkydownLottiePlaybackPolicy()
        precondition(player.decide(repeats: false, active: gate.allowsAnimation(isAdded: true),
            visible: true, foreground: true, suppressed: false) == .play)
        player.completed(repeats: false)
        let unchanged = gate
        gate.observe(isAdded: true)
        precondition(gate == unchanged)
        precondition(player.decide(repeats: false, active: gate.allowsAnimation(isAdded: true),
            visible: true, foreground: true, suppressed: false) == .rest)

        restored.observe(isAdded: false) // Failure or selection reset removes the old cue.
        precondition(!restored.allowsAnimation(isAdded: false))
        restored.observe(isAdded: true)
        precondition(restored.allowsAnimation(isAdded: true))

        gate.disappear()
        precondition(!gate.allowsAnimation(isAdded: true))
        gate.observe(isAdded: false)
        gate.observe(isAdded: true) // Hidden changes must not rearm the presentation.
        precondition(!gate.allowsAnimation(isAdded: true))
        gate.appear(isAdded: true)
        precondition(!gate.allowsAnimation(isAdded: true))
        var remountedPlayer = SkydownLottiePlaybackPolicy()
        precondition(remountedPlayer.decide(repeats: false, active: gate.allowsAnimation(isAdded: true),
            visible: true, foreground: true, suppressed: false) == .rest)

        gate.disappear()
        gate.appear(isAdded: false)
        gate.observe(isAdded: true)
        precondition(gate.allowsAnimation(isAdded: true))
        gate.appear(isAdded: true) // Repeated onAppear with existing Added always disarms.
        precondition(!gate.allowsAnimation(isAdded: true))
        print("Cart confirmation policy: initial/restored Added, synchronous success, retry/reset, finite completion and hidden/return sequences passed. No native-renderer acceptance.")
    }
}
