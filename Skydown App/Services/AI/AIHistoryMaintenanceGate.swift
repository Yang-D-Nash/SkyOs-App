import Foundation

/// Coalesces legacy full maintenance scans in this service instance; not a global billing cap.
final class AIHistoryMaintenanceGate {
    private struct Key: Hashable { let uid: String; let source: String; let retentionDays: Int }
    private let lock = NSLock()
    private var running: Set<Key> = []
    private var lastSuccess: [Key: Date] = [:]

    func begin(uid: String, source: AIScriptHistorySource, retentionDays: Int, now: Date = .now) -> Bool {
        lock.withLock {
            let key = Key(uid: uid, source: source.rawValue, retentionDays: retentionDays)
            guard !running.contains(key) else { return false }
            if let last = lastSuccess[key], now >= last, now.timeIntervalSince(last) < 15 * 60 { return false }
            running.insert(key)
            return true
        }
    }

    func finish(uid: String, source: AIScriptHistorySource, retentionDays: Int, succeeded: Bool) {
        lock.withLock {
            let key = Key(uid: uid, source: source.rawValue, retentionDays: retentionDays)
            running.remove(key)
            if succeeded { lastSuccess[key] = .now }
        }
    }
}
