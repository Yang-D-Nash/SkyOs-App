import AVFoundation
import Foundation

@main @MainActor struct NativeVideoTransportMemoryChecks {
    private static var assertions = 0
    private static func expect(_ value: @autoclosure () -> Bool, _ message: String) {
        precondition(value(), message)
        assertions += 1
    }
    private static func video(_ id: String = "A", source: String = "a") -> SkydownVideoHubItem {
        .init(id: id, nativePlaybackURLString: "https://example.invalid/\(source).mp4", isPlayable: true)
    }
    private static func drainMainQueue() async {
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
    }
    private static func failAtSeven(_ manager: VideoPlaybackManager, work: SkydownVideoHubItem) async {
        manager.play(video: work)
        manager.player.sampledSeconds = 7
        manager.player.currentItem!.status = .failed
        await drainMainQueue()
        expect(manager.playingVideoID == nil && manager.player.currentItem == nil,
            "The actual failure observer must pause/discard the failed item")
    }
    private static func retainedNavigationAndCoordinator() {
        let manager = VideoPlaybackManager(), work = video()
        let creations = AVPlayer.creations
        manager.play(video: work)
        let item = manager.player.currentItem
        manager.player.sampledSeconds = 7
        SkydownMediaPlaybackCoordinator.shared.pauseActive()
        expect(!manager.player.isPlaying && manager.playingVideoID == nil,
            "The real coordinator must interrupt the actual manager")
        expect(manager.player.currentItem === item && manager.player.sampledSeconds == 7,
            "Navigation pauses without discarding the same transport/position")
        manager.load(video: work)
        expect(!manager.player.isPlaying && manager.player.playCount == 1,
            "Loading a retained selection is not a play request")
        manager.play(video: work)
        expect(manager.player.currentItem === item && manager.player.seeks.isEmpty && manager.player.sampledSeconds == 7,
            "Explicit same-source resume must retain its current item and time")
        expect(AVPlayer.creations == creations,
            "This manager must use only the memory-shadowed player, without rebuilding a healthy transport")
        manager.stop()
        print("PASS actual VideoPlaybackManager: retained pause/resume and real coordinator interruption")
    }
    private static func changedSourceAndClear() {
        let manager = VideoPlaybackManager(), original = video(), replacement = video(source: "a-new")
        manager.play(video: original)
        let oldItem = manager.player.currentItem!
        manager.player.sampledSeconds = 7
        manager.pauseForNavigation()
        manager.play(video: replacement)
        expect(manager.player.currentItem !== oldItem && manager.player.sampledSeconds == 0 && manager.player.seeks.isEmpty,
            "An exact source replacement under the same catalog ID must start at zero")
        manager.stop()
        expect(manager.selectedVideoID == nil && manager.playingVideoID == nil && manager.player.currentItem == nil,
            "Explicit clear must discard both selection and actual prepared transport")
        manager.play(video: original)
        expect(manager.player.sampledSeconds == 0 && manager.player.seeks.isEmpty,
            "Cleared work must not silently restore an old position")
        manager.stop()
        print("PASS actual VideoPlaybackManager: source replacement and explicit clear")
    }
    private static func failedRetryRestoresCheckpoint() async {
        let manager = VideoPlaybackManager(), work = video()
        await failAtSeven(manager, work: work)
        manager.pauseForNavigation()
        manager.load(video: work)
        expect(manager.player.currentItem == nil, "Passive load cannot rebuild/retry a failed transport")
        manager.play(video: work)
        expect(manager.player.seeks.count == 1 && manager.player.seeks[0].target == 7 && !manager.player.isPlaying,
            "Explicit failed retry must seek the captured seven-second checkpoint before play")
        manager.player.completeSeek(0, finished: true)
        await drainMainQueue()
        expect(manager.player.isPlaying && manager.player.sampledSeconds == 7,
            "Only the successful current restore completion may start playback")
        manager.stop()
        print("PASS actual VideoPlaybackManager: failure, passive return and explicit checkpoint retry")
    }
    private static func unsuccessfulRestoreDoesNotEraseCheckpoint() async {
        let manager = VideoPlaybackManager(), work = video()
        await failAtSeven(manager, work: work)
        manager.play(video: work)
        manager.player.completeSeek(0, finished: false)
        await drainMainQueue()
        expect(!manager.player.isPlaying && manager.playingVideoID == nil && manager.player.sampledSeconds == 0,
            "An unsuccessful restore does not play or invent a seeked native time")
        manager.pauseForNavigation()
        manager.play(video: work)
        expect(manager.player.seeks.count == 2 && manager.player.seeks[1].target == 7 && !manager.player.isPlaying,
            "Failed restore completion plus repeated pause must preserve target seven, not overwrite it with native zero")
        manager.player.completeSeek(1, finished: true)
        await drainMainQueue()
        expect(manager.player.isPlaying && manager.player.sampledSeconds == 7,
            "The next explicit play retries the original restore checkpoint")
        manager.stop()
        print("PASS actual VideoPlaybackManager: cancelled restore completion keeps checkpoint seven")
    }
    private static func staleSeekAndFailureCannotAffectNewWork() async {
        let manager = VideoPlaybackManager(), first = video(), second = video("B", source: "b")
        await failAtSeven(manager, work: first)
        manager.play(video: first)
        let oldSeekItem = manager.player.currentItem!
        manager.pauseForNavigation()
        manager.player.completeSeek(0, finished: true)
        await drainMainQueue()
        expect(!manager.player.isPlaying && manager.playingVideoID == nil,
            "A seek completed after navigation pause cannot autoplay")
        manager.play(video: first)
        expect(manager.player.seeks.count == 2 && manager.player.seeks[1].target == 7,
            "Explicit re-entry retries the still-pending checkpoint")
        oldSeekItem.status = .failed // Enqueues the production callback before a new selection replaces it.
        manager.play(video: second)
        let freshItem = manager.player.currentItem!
        let freshPlayCount = manager.player.playCount
        manager.player.completeSeek(1, finished: true)
        NotificationCenter.default.post(name: AVPlayerItem.didPlayToEndTimeNotification, object: oldSeekItem)
        await drainMainQueue()
        expect(manager.player.currentItem === freshItem && manager.selectedVideoID == "B" && manager.playingVideoID == "B",
            "Old seek/failure/end callbacks must not replace, clear or mark the new work failed")
        expect(manager.player.playCount == freshPlayCount && manager.player.isPlaying && manager.player.sampledSeconds == 0,
            "A stale restore completion cannot play twice or seek the new item to the old checkpoint")
        let oldTicket = manager.play(video: second)
        manager.pauseForNavigation()
        _ = manager.play(video: second)
        manager.pauseIfCurrent(oldTicket)
        expect(manager.player.isPlaying, "A late dismissal ticket cannot pause a newer explicit play")
        manager.stop()
        print("PASS actual VideoPlaybackManager: old seek/failure/end and late dismissal fences")
    }
    private static func manualSeekRetiresPendingRestore() async {
        let manager = VideoPlaybackManager(), work = video()
        await failAtSeven(manager, work: work)
        manager.play(video: work)
        _ = manager.seek(by: 3, video: work)
        expect(manager.player.seeks.count == 2 && manager.player.seeks[0].target == 7 && manager.player.seeks[1].target == 3,
            "A new explicit seek must replace, not reuse, the pending seven-second restore")
        manager.player.completeSeek(0, finished: true)
        NotificationCenter.default.post(name: AVPlayerItem.didPlayToEndTimeNotification, object: manager.player.currentItem)
        await drainMainQueue()
        expect(!manager.player.isPlaying,
            "An obsolete restore completion or end notification during the new seek cannot start or finish playback")
        manager.player.completeSeek(1, finished: true)
        await drainMainQueue()
        expect(manager.player.isPlaying && manager.player.sampledSeconds == 3,
            "Only the newer explicit seek may resume at its own target")
        manager.pauseForNavigation()
        manager.player.currentItem!.status = .failed
        manager.play(video: work)
        expect(manager.player.seeks.last?.target == 3,
            "A subsequent rebuild must retain the newer manual checkpoint, not the retired restore target")
        manager.stop()
        await drainMainQueue()
        print("PASS actual VideoPlaybackManager: explicit seek retires pending restore and supersedes its callbacks")
    }
    private static func completedWorkNeedsExplicitReplayAtZero() async {
        let manager = VideoPlaybackManager(), work = video()
        manager.play(video: work)
        manager.player.sampledSeconds = 30
        NotificationCenter.default.post(name: AVPlayerItem.didPlayToEndTimeNotification, object: manager.player.currentItem)
        await drainMainQueue()
        expect(!manager.player.isPlaying && manager.playingVideoID == nil && manager.selectedVideoID == work.id,
            "A real current-item end notification must stop playback without clearing the selected work")
        manager.load(video: work)
        expect(!manager.player.isPlaying, "Passive return after completion cannot replay")
        manager.play(video: work)
        expect(manager.player.seeks.last?.target == 0 && !manager.player.isPlaying,
            "Explicit replay of completed work must seek zero before starting")
        manager.player.completeSeek(0, finished: true)
        await drainMainQueue()
        expect(manager.player.isPlaying && manager.player.sampledSeconds == 0,
            "Only the current replay seek completion may start at zero")
        manager.stop()
        print("PASS actual VideoPlaybackManager: current completion, passive return and explicit replay zero")
    }
    private static func audioInterruptionsPauseWithoutAutomaticReturn() async {
        let manager = VideoPlaybackManager(), work = video()
        let oldTicket = manager.play(video: work)
        manager.player.sampledSeconds = 7
        NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
            userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.began.rawValue])
        await drainMainQueue()
        expect(!manager.player.isPlaying && manager.playingVideoID == nil && manager.player.sampledSeconds == 7,
            "The actual began-interruption observer must pause while retaining its checkpoint")
        NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
            userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.ended.rawValue])
        await drainMainQueue()
        expect(!manager.player.isPlaying && manager.player.playCount == 1,
            "An ended interruption cannot resume a paused work")
        manager.play(video: work)
        manager.pauseIfCurrent(oldTicket)
        NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
            userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.ended.rawValue])
        await drainMainQueue()
        expect(manager.player.isPlaying && manager.player.sampledSeconds == 7 && manager.player.seeks.isEmpty,
            "Only explicit play resumes; retired tickets and a new ended notice do not interrupt it")
        NotificationCenter.default.post(name: AVAudioSession.routeChangeNotification, object: nil,
            userInfo: [AVAudioSessionRouteChangeReasonKey: AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue])
        await drainMainQueue()
        expect(!manager.player.isPlaying && manager.playingVideoID == nil && manager.player.sampledSeconds == 7,
            "Disconnecting the old output device must pause, not discard the current checkpoint")
        manager.stop()
        print("PASS actual VideoPlaybackManager: audio began/ended and removed output pause without autoresume")
    }
    private static func directNativeControlsJoinOwnershipAndInterruption() async {
        let manager = VideoPlaybackManager(), work = video()
        var otherPauses = 0
        let other = SkydownMediaPlaybackCoordinator.shared.makeRegistration { otherPauses += 1 }
        manager.load(video: work)
        other.activate()
        manager.player.play() // The real AVKit surface talks directly to the retained player.
        await drainMainQueue()
        expect(manager.playingVideoID == work.id && otherPauses == 1,
            "Direct native controls must adopt the exact loaded item into the actual media coordinator")
        manager.player.sampledSeconds = 21
        NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
            userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.began.rawValue])
        expect(!manager.player.isPlaying && manager.playingVideoID == nil && manager.player.sampledSeconds == 21,
            "A native-control-started item also has a current interruption observer and retained position")
        let count = manager.player.playCount
        NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
            userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.ended.rawValue])
        await drainMainQueue()
        expect(!manager.player.isPlaying && manager.player.playCount == count,
            "Native control playback does not resume when the interruption ends")
        manager.player.play(); await drainMainQueue()
        expect(manager.player.isPlaying && manager.playingVideoID == work.id,
            "A new explicit AVKit Play is admitted again without replacing the source")
        manager.player.pause(); await drainMainQueue()
        expect(manager.playingVideoID == nil && !manager.player.isPlaying,
            "Direct native Pause releases the actual manager intent instead of leaving a stale playing badge")
        manager.stop(); withExtendedLifetime(other) {}
        print("PASS actual VideoPlaybackManager/activity monitor: direct AVKit controls, admission, focus and native Pause")
    }
    private static func foregroundRevokesPendingSeekAndRejectsLateNativePlay() async {
        let coordinator = SkydownMediaPlaybackCoordinator.shared
        let manager = VideoPlaybackManager(), work = video()
        await failAtSeven(manager, work: work)
        manager.play(video: work)
        let count = manager.player.playCount
        coordinator.setForeground(false)
        manager.player.completeSeek(0, finished: true); await drainMainQueue()
        expect(!manager.player.isPlaying && manager.playingVideoID == nil && manager.player.playCount == count,
            "A restore seek completed after background loss must not start native playback")
        expect(manager.play(video: work) == nil && manager.seek(by: 5, video: work) == nil,
            "Inactive manager Play and Seek are rejected before they prepare or dispatch a new native intent")
        manager.player.play(); await drainMainQueue()
        expect(!manager.player.isPlaying && manager.playingVideoID == nil,
            "Late direct AVKit Play is paused by the persistent monitor while the app is inactive")
        let afterLateNative = manager.player.playCount
        coordinator.setForeground(true); await drainMainQueue()
        expect(!manager.player.isPlaying && manager.player.playCount == afterLateNative,
            "Returning to foreground does not replay a refused native intent")
        manager.player.play(); await drainMainQueue()
        expect(manager.player.seeks.last?.target == 7 && !manager.player.isPlaying,
            "Explicit native-control foreground retry still owns and seeks the original pending seven-second restore")
        manager.player.completeSeek(1, finished: true); await drainMainQueue()
        expect(manager.player.isPlaying, "Only the newest explicit foreground restore completion may play")
        manager.stop()
        print("PASS actual VideoPlaybackManager: background seek cancellation, inactive native controls and explicit return")
    }
    private static func queuedOldActivityCannotAdoptNewSource() async {
        let manager = VideoPlaybackManager(), first = video(), second = video("B", source: "b")
        manager.load(video: first)
        manager.player.timeControlStatus = .waitingToPlayAtSpecifiedRate
        manager.load(video: second)
        await drainMainQueue()
        expect(manager.selectedVideoID == "B" && manager.playingVideoID == nil && !manager.player.isPlaying,
            "An old queued time-control watch cannot adopt or start the replacement item")
        manager.player.timeControlStatus = .waitingToPlayAtSpecifiedRate
        await drainMainQueue()
        expect(manager.playingVideoID == "B", "Actual native buffering intent adopts only the current item")
        SkydownMediaPlaybackCoordinator.shared.setForeground(false)
        expect(manager.playingVideoID == nil && !manager.player.isPlaying,
            "Background revocation also disarms native buffering before first playback")
        SkydownMediaPlaybackCoordinator.shared.setForeground(true)
        manager.stop()
        print("PASS actual VideoPlaybackManager/activity monitor: source-watch generations and native buffering")
    }
    private static func reentrantAdmissionCannotPlayOrOverwriteNewerState() async {
        let coordinator = SkydownMediaPlaybackCoordinator.shared
        let manager = VideoPlaybackManager(), work = video()
        var revoked = false
        let blocker = coordinator.makeRegistration {
            guard !revoked else { return }
            revoked = true; coordinator.setForeground(false)
        }
        expect(manager.play(video: work) == nil, "A video admission revoked during another owner's pause returns no valid ticket")
        expect(revoked && !manager.player.isPlaying && manager.playingVideoID == nil && manager.player.playCount == 0,
            "The revoked old start cannot overwrite paused state or issue a late Play")
        coordinator.setForeground(true)
        manager.play(video: work)
        let ticket = manager.seek(by: 4, video: work)
        expect(ticket != nil && manager.player.seeks.count == 1, "A foreground manual seek is dispatched normally")
        coordinator.setForeground(false)
        manager.player.completeSeek(0, finished: true); await drainMainQueue()
        expect(!manager.player.isPlaying && manager.playingVideoID == nil && manager.player.playCount == 1,
            "A revoked seek completion cannot replay an invalidated intent")
        coordinator.setForeground(true)
        manager.stop()
        var replaced = false
        let second = video("B", source: "b")
        let replacement = coordinator.makeRegistration { [weak manager] in
            guard !replaced else { return }
            replaced = true; manager?.play(video: second)
        }
        let priorPlays = manager.player.playCount
        expect(manager.play(video: work) == nil && manager.playingVideoID == "B" && manager.selectedVideoID == "B",
            "An old admission cannot publish its work over a newer reentrant source")
        expect(manager.player.playCount == priorPlays + 1 && manager.player.currentItem?.asset is AVURLAsset,
            "Only the newer reentrant source issues Play, not the resumed outer admission")
        manager.stop(); withExtendedLifetime((blocker, replacement)) {}
        print("PASS actual VideoPlaybackManager: reentrant Play/seek admission and no stale state overwrite")
    }
    private static func sourceOwnedFullscreenAndHeroSeekingUsesTheSameAdmissionContract() async {
        let coordinator = SkydownMediaPlaybackCoordinator.shared
        let manager = VideoPlaybackManager()
        let source = NativeVideoPlaybackPolicy.Identity(id: "home-or-hero", sourceURL: "https://example.invalid/hero.mp4")
        manager.load(source: source)
        expect(manager.selectedVideoID == source.id && manager.playingVideoID == nil && manager.player.playCount == 0,
            "Source-only Home/hero loading uses the owner without starting native playback")
        manager.play(source: source); manager.player.sampledSeconds = 6
        expect(manager.seek(by: 4, source: source) != nil && manager.player.seeks.last?.target == 10,
            "The DTO-free source seek used by fullscreen/hero targets the exact retained source")
        coordinator.setForeground(false)
        manager.player.completeSeek(0, finished: true); await drainMainQueue()
        expect(!manager.player.isPlaying && manager.playingVideoID == nil,
            "Source-only seek completion cannot resume after foreground loss")
        coordinator.setForeground(true)
        let wrong = NativeVideoPlaybackPolicy.Identity(id: "other", sourceURL: source.sourceURL)
        expect(manager.seek(by: 1, source: wrong) == nil, "A matching URL with a different source work cannot issue seek")
        manager.play(source: source)
        expect(!manager.player.isPlaying && manager.player.seeks.last?.target == 10,
            "Explicit source-only resume retains the interrupted seek target and waits for its own completion")
        manager.player.completeSeek(1, finished: true); await drainMainQueue()
        expect(manager.player.isPlaying && manager.player.sampledSeconds == 10,
            "Only the current source-owned restore completion may play")
        manager.stop()
        print("PASS actual VideoPlaybackManager: Home/fullscreen/hero source-only loading, seeking and interruption")
    }
    static func main() async {
        retainedNavigationAndCoordinator()
        changedSourceAndClear()
        await failedRetryRestoresCheckpoint()
        await unsuccessfulRestoreDoesNotEraseCheckpoint()
        await staleSeekAndFailureCannotAffectNewWork()
        await manualSeekRetiresPendingRestore()
        await completedWorkNeedsExplicitReplayAtZero()
        await audioInterruptionsPauseWithoutAutomaticReturn()
        await directNativeControlsJoinOwnershipAndInterruption()
        await foregroundRevokesPendingSeekAndRejectsLateNativePlay()
        await queuedOldActivityCannotAdoptNewSource()
        await reentrantAdmissionCannotPlayOrOverwriteNewerState()
        await sourceOwnedFullscreenAndHeroSeekingUsesTheSameAdmissionContract()
        print("Native video adapter memory checks: 13 actual-manager scenarios, \(assertions) assertions passed. Production manager/policy/coordinator/activity monitor/notification helper with current-module memory player/item/asset/time/KVO/audio-notification shadows; no AVFoundation object construction, playback, provider, network, SDK account, installation or live changes. This proves injected callback ordering, not native AVPlayer timing/seek accuracy or SDK audio-event delivery.")
    }
}
