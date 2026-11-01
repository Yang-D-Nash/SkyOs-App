import Foundation

/// Local auth lifecycle only. Returning to the same UID does not revive old requests.
final class DirectChatAccountEpoch: @unchecked Sendable {
    private let lock = NSLock()
    private var uid: String?
    private var epoch = 0
    init(uid: String?) { self.uid = uid }
    @discardableResult func observe(uid: String?) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard self.uid != uid else { return false }
        self.uid = uid; epoch += 1
        return true
    }
    func capture(uid: String) -> Int? {
        lock.lock(); defer { lock.unlock() }
        return self.uid == uid ? epoch : nil
    }
    func accepts(uid: String, epoch: Int) -> Bool {
        lock.lock(); defer { lock.unlock() }
        return self.uid == uid && self.epoch == epoch
    }
}
