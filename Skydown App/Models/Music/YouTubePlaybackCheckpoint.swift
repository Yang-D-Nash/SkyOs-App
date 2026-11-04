import Foundation

enum YouTubePlaybackState: String, Codable { case ready, playing, paused, ended, error }

struct YouTubePlaybackSample: Equatable {
    let sequence: Int64
    let state: YouTubePlaybackState
    let seconds: Double?
    let duration: Double?
}

struct YouTubePlaybackLease: Equatable {
    let videoID: String
    let token: String
    let epoch: UInt64
    let startSeconds: Double
}

/// Bounded account-local RAM, keyed by canonical provider identity, not tracking URLs or labels.
final class YouTubePlaybackCheckpoint {
    private struct Entry {
        var seconds: Double?
        var token: String
        var active = true
        var sequence: Int64 = 0
        var hasPlayed = false
        var failed = false
    }
    private let capacity: Int
    private var entries: [String: Entry] = [:]
    private var order: [String] = []
    private var epoch: UInt64 = 0
    var count: Int { entries.count }

    init(capacity: Int = 12) { self.capacity = max(1, min(capacity, 12)) }

    func begin(videoID: String, token: String) -> YouTubePlaybackLease? {
        guard Self.validVideoID(videoID), Self.validToken(token), entries[videoID]?.token != token else { return nil }
        let position = entries[videoID]?.seconds
        entries[videoID] = Entry(seconds: position, token: token)
        touch(videoID)
        return .init(videoID: videoID, token: token, epoch: epoch, startSeconds: position ?? 0)
    }

    func isCurrent(_ lease: YouTubePlaybackLease) -> Bool {
        lease.epoch == epoch && entries[lease.videoID]?.active == true && entries[lease.videoID]?.token == lease.token
    }

    @discardableResult
    func receive(_ sample: YouTubePlaybackSample, lease: YouTubePlaybackLease) -> Bool {
        guard isCurrent(lease), var entry = entries[lease.videoID], !entry.failed,
              sample.sequence > entry.sequence, sample.sequence <= 2_147_483_647,
              Self.validTime(sample.seconds), Self.validTime(sample.duration) else { return false }
        entry.sequence = sample.sequence
        var accepted = true
        var wrotePosition = false
        switch sample.state {
        case .ready: break
        case .error: entry.failed = true
        case .playing:
            entry.hasPlayed = true
            if let value = sample.seconds { entry.seconds = value; wrotePosition = true }
        case .paused:
            if entry.hasPlayed {
                if let value = sample.seconds { entry.seconds = value; wrotePosition = true }
            } else { accepted = false }
        case .ended:
            if entry.hasPlayed { entry.seconds = 0; wrotePosition = true }
            else { accepted = false }
        }
        entries[lease.videoID] = entry
        if wrotePosition { touch(lease.videoID) }
        return accepted
    }

    func close(_ lease: YouTubePlaybackLease) {
        guard isCurrent(lease) else { return }
        entries[lease.videoID]?.active = false
    }

    func reset() { epoch &+= 1; entries.removeAll(); order.removeAll() }
    func savedPosition(videoID: String) -> Double? { entries[videoID]?.seconds }

    static func validVideoID(_ value: String) -> Bool {
        value.utf8.count == 11 && value.utf8.allSatisfy {
            (65...90).contains($0) || (97...122).contains($0) || (48...57).contains($0) || $0 == 45 || $0 == 95
        }
    }
    private static func validToken(_ value: String) -> Bool {
        !value.isEmpty && value.utf8.count <= 128 && value.utf8.allSatisfy { (33...126).contains($0) }
    }
    private static func validTime(_ value: Double?) -> Bool {
        value.map { $0.isFinite && $0 >= 0 && $0 <= 86_400 } ?? true
    }
    private func touch(_ id: String) {
        order.removeAll { $0 == id }; order.append(id)
        while order.count > capacity { entries.removeValue(forKey: order.removeFirst()) }
    }
}
