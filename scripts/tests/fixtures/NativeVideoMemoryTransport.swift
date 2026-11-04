import Foundation

// Current-module shadows intentionally resolve every production AVPlayer/Item construction to memory.
// AVFoundation remains imported by the unmodified manager; no SDK player, asset or network is created.
struct CMTime {
    let seconds: Double
    init(seconds: Double, preferredTimescale: Int32) { self.seconds = seconds }
    static let zero = CMTime(seconds: 0, preferredTimescale: 600)
}

enum MemoryVideoStatus: Equatable { case unknown, readyToPlay, failed }
enum MemoryTimeControlStatus: Equatable { case paused, waitingToPlayAtSpecifiedRate, playing }
struct NSKeyValueObservedChange<Value> {}
final class AVAudioSession {
    enum Category { case playback }
    enum Mode { case `default` }
    private static let instance = AVAudioSession()
    static func sharedInstance() -> AVAudioSession { instance }
    private(set) var activations = 0
    func setCategory(_ category: Category, mode: Mode) throws {}
    func setActive(_ active: Bool) throws { if active { activations += 1 } }
    static let interruptionNotification = Notification.Name("MemoryAudioSessionInterruption")
    static let routeChangeNotification = Notification.Name("MemoryAudioSessionRouteChange")
    enum InterruptionType: UInt { case ended = 0, began = 1 }
    enum RouteChangeReason: UInt { case unknown = 0, oldDeviceUnavailable = 2 }
}
let AVAudioSessionInterruptionTypeKey = "MemoryAudioSessionInterruptionType"
let AVAudioSessionRouteChangeReasonKey = "MemoryAudioSessionRouteChangeReason"
class AVAsset {}
final class AVURLAsset: AVAsset {
    let url: URL
    init(url: URL) { self.url = url }
}

final class NSKeyValueObservation {
    private var cancel: (() -> Void)?
    init(cancel: @escaping () -> Void) { self.cancel = cancel }
    func invalidate() { let action = cancel; cancel = nil; action?() }
    deinit { invalidate() }
}

final class AVPlayerItem: NSObject {
    static let didPlayToEndTimeNotification = Notification.Name("AVPlayerItemDidPlayToEndTimeNotification")
    static let timeJumpedNotification = Notification.Name("AVPlayerItemTimeJumpedNotification")
    let asset: AVAsset
    var duration = CMTime(seconds: 60, preferredTimescale: 600)
    var status = MemoryVideoStatus.readyToPlay { didSet { callbacks.values.forEach { $0(self) } } }
    private(set) var cancelledSeekCount = 0
    private var callbacks: [UUID: (AVPlayerItem) -> Void] = [:]
    init(url: URL) { asset = AVURLAsset(url: url) }
    func cancelPendingSeeks() { cancelledSeekCount += 1 }
    func observe<Value>(_ keyPath: KeyPath<AVPlayerItem, Value>, options: NSKeyValueObservingOptions,
                        changeHandler: @escaping (AVPlayerItem, NSKeyValueObservedChange<Value>) -> Void) -> NSKeyValueObservation {
        let id = UUID()
        callbacks[id] = { item in changeHandler(item, NSKeyValueObservedChange()) }
        if options.contains(.initial) { callbacks[id]?(self) }
        return NSKeyValueObservation { [weak self] in self?.callbacks[id] = nil }
    }
}

final class AVPlayer: NSObject {
    struct Seek {
        let target: Double
        let item: AVPlayerItem?
        let completion: (Bool) -> Void
    }
    private(set) static var creations = 0
    private(set) static var lastCreated: AVPlayer?
    var status = MemoryVideoStatus.readyToPlay { didSet { callbacks.values.forEach { $0(self) } } }
    var timeControlStatus = MemoryTimeControlStatus.paused { didSet { callbacks.values.forEach { $0(self) } } }
    private(set) var currentItem: AVPlayerItem?
    var sampledSeconds: Double = 0
    private(set) var isPlaying = false
    private(set) var playCount = 0
    private(set) var pauseCount = 0
    private(set) var replacementCount = 0
    private(set) var seeks: [Seek] = []
    private var callbacks: [UUID: (AVPlayer) -> Void] = [:]
    override init() { Self.creations += 1; super.init(); Self.lastCreated = self }
    convenience init(url: URL) { self.init(); replaceCurrentItem(with: AVPlayerItem(url: url)) }
    func replaceCurrentItem(with item: AVPlayerItem?) {
        currentItem = item
        sampledSeconds = 0
        isPlaying = false
        replacementCount += 1
    }
    func currentTime() -> CMTime { CMTime(seconds: sampledSeconds, preferredTimescale: 600) }
    func pause() { pauseCount += 1; isPlaying = false; timeControlStatus = .paused }
    func play() { playCount += 1; isPlaying = true; timeControlStatus = .playing }
    func seek(to target: CMTime, toleranceBefore: CMTime, toleranceAfter: CMTime,
              completionHandler: @escaping (Bool) -> Void) {
        seeks.append(.init(target: target.seconds, item: currentItem, completion: completionHandler))
    }
    func completeSeek(_ index: Int, finished: Bool) {
        precondition(seeks.indices.contains(index), "Only an actually dispatched seek may complete")
        let seek = seeks[index]
        if finished, currentItem === seek.item { sampledSeconds = seek.target }
        seek.completion(finished)
    }
    func observe<Value>(_ keyPath: KeyPath<AVPlayer, Value>, options: NSKeyValueObservingOptions,
                        changeHandler: @escaping (AVPlayer, NSKeyValueObservedChange<Value>) -> Void) -> NSKeyValueObservation {
        let id = UUID()
        callbacks[id] = { player in changeHandler(player, NSKeyValueObservedChange()) }
        if options.contains(.initial) { callbacks[id]?(self) }
        return NSKeyValueObservation { [weak self] in self?.callbacks[id] = nil }
    }
}

// Minimal public DTO boundary: no catalog loading, provider resolution or Firebase initialization.
struct SkydownVideoHubItem {
    let id: String
    let nativePlaybackURLString: String
    let isPlayable: Bool
}
