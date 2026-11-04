import Foundation

@main @MainActor struct AgentMediaPlaybackMemoryChecks {
    private static var assertions = 0
    private static func expect(_ value: @autoclosure () -> Bool, _ context: String) {
        precondition(value(), context); assertions += 1
    }
    private static func drain() async {
        await withCheckedContinuation { continuation in DispatchQueue.main.async { continuation.resume() } }
    }
    static func main() async {
        let coordinator = SkydownMediaPlaybackCoordinator.shared
        let url = URL(string: "https://example.invalid/agent.m4a")!
        let epoch = UUID()
        coordinator.setForeground(true)
        do {
            let manager = VideoPlaybackManager(), owner = AgentMediaPlaybackSession(playback: manager)
            owner.observeAccount(epoch); owner.prepare(url: url, epoch: epoch)
            expect(owner.player.currentItem != nil && !owner.isPlaying && owner.player.playCount == 0,
                "Generated result loading prepares only the exact source without playing")
            owner.toggle(epoch: epoch); owner.player.sampledSeconds = 8
            expect(owner.isPlaying && owner.player.isPlaying, "Explicit generated-audio Play uses the managed native owner")
            let item = owner.player.currentItem, plays = owner.player.playCount
            owner.pause(); owner.prepare(url: url, epoch: epoch)
            expect(owner.player.currentItem === item && owner.player.sampledSeconds == 8 && owner.player.playCount == plays,
                "Repeated appearance/preparation retains the paused generated result without restarting")
            owner.toggle(epoch: epoch)
            NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
                userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.began.rawValue])
            expect(!owner.isPlaying && !owner.player.isPlaying && owner.player.sampledSeconds == 8,
                "Generated audio shares native interruption and retained-position semantics")
            let beforeReturn = owner.player.playCount
            NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
                userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.ended.rawValue])
            coordinator.setForeground(false); coordinator.setForeground(true); await drain()
            expect(owner.player.playCount == beforeReturn && !owner.isPlaying,
                "Focus/foreground return cannot start a generated result")
            owner.player.play(); await drain()
            expect(owner.isPlaying, "Direct AVKit generated-video controls also enter managed playback")
            coordinator.setForeground(false)
            expect(!owner.isPlaying && !owner.player.isPlaying, "Foreground revocation disarms direct generated-video playback")
            owner.toggle(epoch: epoch)
            expect(!owner.isPlaying && !owner.player.isPlaying, "A late explicit generated-media action remains refused while inactive")
            coordinator.setForeground(true); owner.pause()
        }
        do {
            let manager = VideoPlaybackManager(), owner = AgentMediaPlaybackSession(playback: manager)
            owner.observeAccount(epoch); owner.prepare(url: url, epoch: epoch); owner.toggle(epoch: epoch)
            let oldItem = owner.player.currentItem!
            owner.observeAccount(UUID())
            expect(owner.player.currentItem == nil && !owner.isPlaying && !owner.player.isPlaying,
                "Account replacement removes the old generated media source rather than merely hiding controls")
            let replacements = owner.player.replacementCount, plays = owner.player.playCount
            owner.observeAccount(epoch); owner.prepare(url: url, epoch: epoch); owner.toggle(epoch: epoch)
            oldItem.status = .failed
            NotificationCenter.default.post(name: AVPlayerItem.didPlayToEndTimeNotification, object: oldItem)
            await drain()
            expect(owner.player.currentItem == nil && owner.player.replacementCount == replacements && owner.player.playCount == plays,
                "A→B→A and late source callbacks cannot rebind a retired generated-result view")
        }
        do {
            let manager = VideoPlaybackManager(), owner = AgentMediaPlaybackSession(playback: manager)
            owner.prepare(url: url, epoch: epoch); owner.toggle(epoch: epoch); owner.player.sampledSeconds = 19
            let oldItem = owner.player.currentItem!
            owner.prepare(url: URL(string: "https://example.invalid/new.mp4")!, epoch: epoch)
            expect(owner.player.currentItem !== oldItem && owner.player.sampledSeconds == 0 && !owner.isPlaying,
                "Generated URL change replaces the exact source at zero without autoplay")
            oldItem.status = .failed; await drain()
            expect(!owner.isPlaying && owner.player.currentItem != nil, "Old generated-source failure cannot discard the newer passive item")
            owner.toggle(epoch: UUID())
            expect(owner.player.currentItem == nil && !owner.isPlaying,
                "A tap arriving from a different canonical epoch retires the old result before Play")
        }
        print("Agent media native memory checks: \(assertions) assertions against actual account-bound session, manager/activity/notification adapters and coordinator; local AV shadows only, no SwiftUI/native player/network/live operation.")
    }
}
