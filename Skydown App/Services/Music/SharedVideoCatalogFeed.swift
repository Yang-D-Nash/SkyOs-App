import Foundation

/// One Firestore listener per catalog scope, shared by every screen that shows the video catalog
/// (Video tab, Music, artist pages). New screens get the last snapshot replayed instead of opening
/// another listener. The public scope stays warm for a short grace period after the last screen
/// leaves, so coming back costs no fresh read; the admin scope stops as soon as nobody observes it.
/// A failed listener is dropped, so the next subscriber (a retry) starts a fresh one.
final class SharedVideoCatalogFeed: @unchecked Sendable {
    typealias Delivery = @MainActor (Result<VideoHubSnapshot, Error>) -> Void
    typealias Listen = (_ emit: @escaping @MainActor (Result<VideoHubSnapshot, Error>) -> Void) -> () -> Void

    static let shared = SharedVideoCatalogFeed()
    static let publicIdleGrace: TimeInterval = 10 * 60

    private struct Scope {
        var isListening = false
        var stopListening: (() -> Void)?
        var latest: Result<VideoHubSnapshot, Error>?
        var subscribers: [UUID: Delivery] = [:]
        var idleToken: UUID?
    }

    private let lock = NSLock()
    private var scopes: [Bool: Scope] = [:]

    func subscribe(isAdmin: Bool, listen: Listen, _ deliver: @escaping Delivery) -> () -> Void {
        let id = UUID()
        lock.lock()
        var scope = scopes[isAdmin] ?? Scope()
        scope.subscribers[id] = deliver
        scope.idleToken = nil
        let needsListener = !scope.isListening
        let replay = needsListener ? nil : scope.latest
        if needsListener {
            scope.isListening = true
            scope.latest = nil
        }
        scopes[isAdmin] = scope
        lock.unlock()

        if needsListener {
            let stop = listen { [weak self] result in
                self?.publish(result, isAdmin: isAdmin)
            }
            lock.lock()
            if scopes[isAdmin]?.isListening == true, scopes[isAdmin]?.stopListening == nil {
                scopes[isAdmin]?.stopListening = stop
                lock.unlock()
            } else {
                lock.unlock()
                stop()
            }
        } else if let replay {
            Task { @MainActor [weak self] in
                self?.deliver(replay, to: id, isAdmin: isAdmin)
            }
        }

        return { [weak self] in
            self?.unsubscribe(id, isAdmin: isAdmin)
        }
    }

    @MainActor
    private func publish(_ result: Result<VideoHubSnapshot, Error>, isAdmin: Bool) {
        lock.lock()
        guard var scope = scopes[isAdmin], scope.isListening else {
            lock.unlock()
            return
        }
        var failedListener: (() -> Void)?
        switch result {
        case .success:
            scope.latest = result
        case .failure:
            failedListener = scope.stopListening
            scope.isListening = false
            scope.stopListening = nil
            scope.latest = nil
        }
        let deliveries = Array(scope.subscribers.values)
        if scope.subscribers.isEmpty && !scope.isListening {
            scopes[isAdmin] = nil
        } else {
            scopes[isAdmin] = scope
        }
        lock.unlock()

        failedListener?()
        deliveries.forEach { $0(result) }
    }

    @MainActor
    private func deliver(_ result: Result<VideoHubSnapshot, Error>, to id: UUID, isAdmin: Bool) {
        lock.lock()
        let delivery = scopes[isAdmin]?.subscribers[id]
        lock.unlock()
        delivery?(result)
    }

    private func unsubscribe(_ id: UUID, isAdmin: Bool) {
        lock.lock()
        guard var scope = scopes[isAdmin] else {
            lock.unlock()
            return
        }
        scope.subscribers[id] = nil
        guard scope.subscribers.isEmpty else {
            scopes[isAdmin] = scope
            lock.unlock()
            return
        }
        if isAdmin || !scope.isListening {
            scopes[isAdmin] = nil
            lock.unlock()
            scope.stopListening?()
            return
        }
        let token = UUID()
        scope.idleToken = token
        scopes[isAdmin] = scope
        lock.unlock()

        DispatchQueue.main.asyncAfter(deadline: .now() + Self.publicIdleGrace) { [weak self] in
            self?.stopIfIdle(token, isAdmin: isAdmin)
        }
    }

    private func stopIfIdle(_ token: UUID, isAdmin: Bool) {
        lock.lock()
        guard let scope = scopes[isAdmin], scope.idleToken == token, scope.subscribers.isEmpty else {
            lock.unlock()
            return
        }
        scopes[isAdmin] = nil
        lock.unlock()
        scope.stopListening?()
    }
}
