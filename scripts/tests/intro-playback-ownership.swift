import Foundation

@main @MainActor struct IntroPlaybackOwnershipChecks {
    private static var assertions = 0
    private static func check(_ value: @autoclosure () -> Bool, _ message: String) {
        precondition(value(), message); assertions += 1
    }
    private static func flush() async {
        await withCheckedContinuation { continuation in DispatchQueue.main.async { continuation.resume() } }
    }
    private static func notify(_ type: AVAudioSession.InterruptionType) {
        NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
            userInfo: [AVAudioSessionInterruptionTypeKey: type.rawValue])
    }

    static func main() async {
        let coordinator = SkydownMediaPlaybackCoordinator.shared
        coordinator.setForeground(true)
        do {
            let owner = IntroPlaybackOwnership()
            var plays = 0, pauses = 0
            owner.bind(play: { plays += 1 }, pause: { pauses += 1 }, configureAudio: { true })
            owner.update(visible: true, foreground: false)
            check(plays == 0 && pauses == 0, "Initial inactive appearance does not play or consume the first-start permit")
            owner.update(visible: true, foreground: true)
            owner.update(visible: true, foreground: true)
            check(plays == 1 && pauses == 0, "First foreground appearance plays once, not on every appearance")
            owner.update(visible: true, foreground: false)
            owner.update(visible: true, foreground: true)
            owner.update(visible: false, foreground: true)
            owner.update(visible: true, foreground: true)
            check(plays == 1 && pauses == 1, "After interruption, scene and appearance returns cannot play again")
            owner.stop()
        }
        do {
            let owner = IntroPlaybackOwnership()
            var plays = 0, pauses = 0
            owner.bind(play: { plays += 1 }, pause: { pauses += 1 }, configureAudio: { true })
            owner.update(visible: true, foreground: true)
            notify(.began)
            check(plays == 1 && pauses == 1, "Actual notification observer pauses the active intro")
            notify(.ended); owner.update(visible: true, foreground: true)
            check(plays == 1 && pauses == 1, "Interruption ended cannot resume the intro")
            owner.bind(play: { plays += 1 }, pause: { pauses += 1 }, configureAudio: { true })
            owner.update(visible: true, foreground: true)
            check(plays == 2, "Only an explicit new bind/replay re-arms the intro")
            NotificationCenter.default.post(name: AVAudioSession.routeChangeNotification, object: nil,
                userInfo: [AVAudioSessionRouteChangeReasonKey: AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue])
            owner.update(visible: true, foreground: true)
            check(plays == 2 && pauses == 2, "Removed output pauses and disarms this replay without another play")
            owner.stop()
        }
        do {
            let owner = IntroPlaybackOwnership()
            var plays = 0, pauses = 0, otherPauses = 0
            owner.bind(play: { plays += 1 }, pause: { pauses += 1 }, configureAudio: { true })
            owner.update(visible: true, foreground: true)
            let other = coordinator.makeRegistration { otherPauses += 1 }
            other.activate()
            check(plays == 1 && pauses == 1, "A different in-app medium takes over the actual intro owner")
            owner.update(visible: true, foreground: true)
            check(otherPauses == 0 && plays == 1, "Appearance cannot steal ownership back from that medium")
            owner.stop()
            withExtendedLifetime(other) {}
        }
        do {
            let owner = IntroPlaybackOwnership()
            var oldPlays = 0, newPlays = 0, pauses = 0
            owner.bind(play: { oldPlays += 1 }, pause: { pauses += 1 }, configureAudio: { true })
            coordinator.setForeground(false)
            owner.update(visible: true, foreground: true) // Initial scene callback can precede the app handler.
            owner.bind(play: { newPlays += 1 }, pause: { pauses += 1 }, configureAudio: { true })
            coordinator.setForeground(true)
            await flush()
            check(oldPlays == 0 && newPlays == 0 && pauses == 0, "A retired queued foreground retry cannot start a replacement")
            owner.update(visible: true, foreground: true)
            check(newPlays == 1, "The replacement only starts through its own current appearance")
            owner.stop()
        }
        do {
            let owner = IntroPlaybackOwnership()
            var plays = 0, pauses = 0
            owner.bind(play: { plays += 1 }, pause: { pauses += 1 }, configureAudio: { true })
            coordinator.setForeground(false)
            owner.update(visible: true, foreground: true)
            coordinator.setForeground(true)
            await flush()
            check(plays == 1 && pauses == 0, "One bounded retry accommodates initial app/scene foreground ordering")
            coordinator.setForeground(false); coordinator.setForeground(true)
            owner.update(visible: true, foreground: true)
            check(plays == 1 && pauses == 1, "Global foreground return cannot replay an already interrupted intro")
            owner.stop()
        }
        do {
            let owner = IntroPlaybackOwnership()
            var plays = 0, pauses = 0, configurations = 0
            owner.bind(play: { plays += 1 }, pause: { pauses += 1 }, configureAudio: { configurations += 1; return false })
            owner.update(visible: true, foreground: true)
            owner.update(visible: true, foreground: true)
            check(plays == 0 && pauses == 1 && configurations == 1, "Failed audio setup does not play or create an automatic retry loop")
            owner.stop(); notify(.began); notify(.ended)
            check(plays == 0 && pauses == 1, "Stopped observers cannot mutate the retired intro")
        }
        do {
            let owner = IntroPlaybackOwnership()
            var oldPlays = 0, newPlays = 0, newPauses = 0
            owner.bind(play: { oldPlays += 1 }, pause: {}, configureAudio: {
                owner.bind(play: { newPlays += 1 }, pause: { newPauses += 1 }, configureAudio: { true })
                owner.update(visible: true, foreground: true)
                return false
            })
            owner.update(visible: true, foreground: true)
            check(oldPlays == 0 && newPlays == 1 && newPauses == 0,
                  "An old configuration result cannot pause a newer explicit replay started reentrantly")
            owner.stop()
            check(newPauses == 1, "Only the current owner's stop pauses the new replay")
        }
        coordinator.setForeground(true)
        print("Intro playback ownership: \(assertions) assertions passed against the actual owner/coordinator/notification adapter with memory play/pause/configure ports. No AVPlayer, file playback, audio session, network or installation.")
    }
}
