import Foundation

@main @MainActor struct AudioPreviewTransportMemoryChecks {
    private static var assertions = 0
    private static func expect(_ condition: @autoclosure () -> Bool, _ context: String) {
        precondition(condition(), context); assertions += 1
    }
    private static func drain() async {
        await withCheckedContinuation { continuation in DispatchQueue.main.async { continuation.resume() } }
    }
    private static func track(_ id: Int = 1) -> Track {
        Track(trackId: id, artistId: 7, spotifyArtistID: "artist", spotifyTrackID: "track-\(id)",
            artistName: "Artist", trackName: "Song \(id)", collectionName: nil, artworkUrl100: nil,
            previewUrl: "https://example.invalid/\(id).m4a", externalURL: nil, wrapperType: nil, releaseDate: nil)
    }
    private static func controller(_ manager: AudioPlayerManager) -> MusicPreviewController {
        let controller = MusicPreviewController(adapter: manager, artistKey: { $0.lowercased() })
        controller.bindAccount("A")
        return controller
    }
    private static func interrupt(_ began: Bool = true) {
        NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
            userInfo: [AVAudioSessionInterruptionTypeKey: (began ? AVAudioSession.InterruptionType.began : .ended).rawValue])
    }
    private static func immediateInterruptAndOutputRemoval() async {
        let adapter = AudioPlayerManager(), session = controller(adapter), work = track()
        session.toggle(work, artist: "Artist"); await drain()
        let native = AVPlayer.lastCreated!
        native.sampledSeconds = 7
        interrupt()
        expect(!native.isPlaying && session.phase == .paused && session.position == 7,
            "Actual incoming interruption pauses native music and reports retained position in the notification delivery")
        let count = native.playCount
        interrupt(false); await drain()
        expect(!native.isPlaying && native.playCount == count && session.phase == .paused,
            "Interruption ending never resumes music or accepts queued Playing")
        session.toggle(work, artist: "Artist"); await drain()
        expect(native.isPlaying && adapter.position == 7 && native.playCount == count + 1,
            "Only explicit same-source Play resumes the retained actual player")
        NotificationCenter.default.post(name: AVAudioSession.routeChangeNotification, object: nil,
            userInfo: [AVAudioSessionRouteChangeReasonKey: AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue])
        expect(!native.isPlaying && session.phase == .paused && session.position == 7,
            "Removing the active output pauses synchronously without discarding its position")
        session.clear()
        print("PASS actual AudioPlayerManager/controller: immediate interruption, output removal, retained explicit resume")
    }
    private static func foregroundRevokesAndLateCallsCannotAllocateOrPlay() async {
        let adapter = AudioPlayerManager(), session = controller(adapter), work = track()
        let coordinator = SkydownMediaPlaybackCoordinator.shared
        session.toggle(work, artist: "Artist"); await drain()
        let native = AVPlayer.lastCreated!; native.sampledSeconds = 11
        coordinator.setForeground(false)
        expect(!native.isPlaying && session.phase == .paused && session.position == 11,
            "Global foreground revocation pauses actual music and preserves its controller position")
        let allocations = AVPlayer.creations, count = native.playCount
        session.toggle(track(2), artist: "Artist")
        await drain()
        expect(AVPlayer.creations == allocations && !native.isPlaying && session.phase == .paused,
            "Late inactive source Play is rejected before constructing another native player")
        coordinator.setForeground(true); await drain()
        expect(native.playCount == count && !native.isPlaying, "Foreground return does not invoke native Play")
        session.clear()
        print("PASS actual AudioPlayerManager/controller: foreground revocation and no inactive IO or automatic return")
    }
    private static func interruptedRestoreCannotAutoplayAndRetryKeepsTarget() async {
        let adapter = AudioPlayerManager(), session = controller(adapter), work = track()
        session.toggle(work, artist: "Artist"); await drain()
        let old = AVPlayer.lastCreated!; old.sampledSeconds = 13
        old.currentItem!.status = .failed; await drain()
        expect(session.phase == .failed && session.position == 13, "Actual item failure retains the current position")
        session.toggle(work, artist: "Artist")
        let restored = AVPlayer.lastCreated!
        expect(restored !== old && restored.seeks.count == 1 && restored.seeks[0].target == 13 && !restored.isPlaying,
            "Actual failed retry seeks the retained target before native playback")
        SkydownMediaPlaybackCoordinator.shared.setForeground(false)
        restored.completeSeek(0, finished: true); await drain()
        expect(!restored.isPlaying && session.phase == .paused && session.position == 13,
            "Seek completion after foreground loss cannot start or overwrite the retained target")
        SkydownMediaPlaybackCoordinator.shared.setForeground(true)
        expect(!restored.isPlaying && restored.playCount == 0, "Foreground return after restore does not autoplay")
        session.toggle(work, artist: "Artist")
        expect(restored.seeks.count == 2 && restored.seeks[1].target == 13, "Explicit retry retains the pending target")
        restored.completeSeek(1, finished: true); await drain()
        expect(restored.isPlaying && session.phase == .playing && session.position == 13,
            "Only the current explicit seek completion plays the retained source")
        session.clear()
        print("PASS actual AudioPlayerManager/controller: failure rebuild, pending restore, foreground loss and explicit retry")
    }
    private static func staleKvoSeekAndEndCannotMutateNewPlay() async {
        let adapter = AudioPlayerManager(), session = controller(adapter)
        session.toggle(track(), artist: "Artist")
        let old = AVPlayer.lastCreated!, item = old.currentItem!
        old.sampledSeconds = 17; item.status = .failed // Queues failure and time-state reads for the old attempt.
        session.toggle(track(2), artist: "Artist")
        let fresh = AVPlayer.lastCreated!
        NotificationCenter.default.post(name: AVPlayerItem.didPlayToEndTimeNotification, object: item)
        await drain()
        expect(fresh !== old && fresh.isPlaying && session.phase == .playing && session.selectedTrack?.trackId == 2,
            "Old item KVO/end callbacks cannot fail, clear or relabel the newer source")
        let count = fresh.playCount
        interrupt(); session.toggle(track(2), artist: "Artist"); await drain()
        expect(fresh.isPlaying && fresh.playCount == count + 1 && session.phase == .playing,
            "An interruption delivered before newer explicit Play cannot return later and pause that newer attempt")
        session.clear()
        print("PASS actual AudioPlayerManager/controller: old KVO/end, interruption then immediate newer Play")
    }
    private static func nativePauseDoesNotDependOnAConsumer() async {
        let adapter = AudioPlayerManager()
        adapter.play(url: URL(string: "https://example.invalid/owned.m4a")!, generation: 1, startPosition: 0)
        let native = AVPlayer.lastCreated!; native.sampledSeconds = 23
        interrupt()
        expect(!native.isPlaying && adapter.position == 23,
            "The adapter itself stops on interruption even without an event subscriber")
        adapter.resume(generation: 2); await drain()
        let other = SkydownMediaPlaybackCoordinator.shared.makeRegistration {}
        other.activate()
        expect(!native.isPlaying && adapter.position == 23,
            "In-app takeover also pauses actual music without relying on a controller callback")
        adapter.clear(); withExtendedLifetime(other) {}
        print("PASS actual AudioPlayerManager: pause is native authority, not an optional consumer side effect")
    }
    private static func reentrantAdmissionCannotDispatchSeekOrPlayAfterRevocation() async {
        let coordinator = SkydownMediaPlaybackCoordinator.shared
        for position in [0.0, 7.0] {
            coordinator.setForeground(true)
            var revoked = false
            let blocker = coordinator.makeRegistration {
                guard !revoked else { return }
                revoked = true; coordinator.setForeground(false)
            }
            let adapter = AudioPlayerManager()
            adapter.play(url: URL(string: "https://example.invalid/reentrant.m4a")!, generation: 1, startPosition: position)
            let native = AVPlayer.lastCreated!
            await drain()
            expect(revoked && !coordinator.isForeground && !native.isPlaying,
                "Synchronous focus admission revocation keeps audio stopped")
            expect(native.seeks.isEmpty && native.playCount == 0,
                "A revoked audio admission dispatches neither initial Play nor pending restore Seek")
            expect(adapter.position == position, "Reentrant revocation retains the intended restore position")
            adapter.clear(); withExtendedLifetime(blocker) {}
        }
        coordinator.setForeground(true)
        print("PASS actual AudioPlayerManager: reentrant admission revocation blocks Play/Seek and preserves target")
    }
    static func main() async {
        SkydownMediaPlaybackCoordinator.shared.setForeground(true)
        await immediateInterruptAndOutputRemoval()
        await foregroundRevokesAndLateCallsCannotAllocateOrPlay()
        await interruptedRestoreCannotAutoplayAndRetryKeepsTarget()
        await staleKvoSeekAndEndCannotMutateNewPlay()
        await nativePauseDoesNotDependOnAConsumer()
        await reentrantAdmissionCannotDispatchSeekOrPlayAfterRevocation()
        print("Audio preview native memory checks: 6 actual-adapter scenarios, \(assertions) assertions. Production AudioPlayerManager/controller/coordinator/notification helper with local AVPlayer/item/time/audio-session shadows only; no SDK player, stream, focus request, network, account or live change.")
    }
}
