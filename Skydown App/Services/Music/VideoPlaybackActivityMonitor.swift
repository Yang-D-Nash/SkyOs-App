import AVFoundation
import Foundation

/// Native AVKit controls bypass manager.play; observe only this exact retained item and watch lifetime.
final class VideoPlaybackActivityMonitor {
    private var revision = UUID()
    private var observation: NSKeyValueObservation?

    func watch(_ player: AVPlayer, item: AVPlayerItem, changed: @escaping () -> Void) {
        stop()
        let attempt = revision
        observation = player.observe(\.timeControlStatus, options: [.initial, .new]) { [weak self, weak player, weak item] _, _ in
            let apply = { [weak self, weak player, weak item] in
                guard let self, let player, let item, self.revision == attempt,
                      player.currentItem === item else { return }
                changed()
            }
            if Thread.isMainThread { apply() } else { DispatchQueue.main.async(execute: apply) }
        }
    }

    func stop() {
        revision = UUID()
        observation?.invalidate(); observation = nil
    }

    deinit { stop() }
}
