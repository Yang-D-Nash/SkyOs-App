import Foundation

/// Owns one foreground subscription scope, its tokens and timeout; no SDK or private chat data.
@MainActor
final class DirectChatLiveConnection {
    private struct Scope: Equatable { let chatID: String?; let status: String? }
    private var scope: Scope?
    private var generation = UUID()
    private var observations: [any DirectChatObservation] = []
    private var timeout: Task<Void, Never>?

    func matches(chatID: String?, status: String?) -> Bool {
        scope == Scope(chatID: chatID, status: status)
    }
    func owns(chatID: String?) -> Bool { scope != nil && scope?.chatID == chatID }
    func isCurrent(_ captured: UUID) -> Bool { generation == captured }

    func begin(chatID: String?, status: String?) -> UUID {
        stop()
        scope = Scope(chatID: chatID, status: status)
        return generation
    }
    func stop() {
        scope = nil
        generation = UUID()
        timeout?.cancel(); timeout = nil
        observations.forEach { $0.cancel() }
        observations = []
    }
    /// A synchronous failure may invalidate the connection before watch returns its token.
    @discardableResult
    func add(_ observation: any DirectChatObservation, generation captured: UUID) -> Bool {
        guard isCurrent(captured) else { observation.cancel(); return false }
        observations.append(observation)
        return true
    }
    func cancelMessageObservations() { observations.dropFirst().forEach { $0.cancel() } }

    func scheduleTimeout(_ onTimeout: @escaping (UUID) -> Void) {
        let captured = generation
        timeout?.cancel()
        timeout = Task { [weak self] in
            do { try await Task.sleep(for: .seconds(15)) } catch { return }
            guard let self, isCurrent(captured) else { return }
            onTimeout(captured)
        }
    }
}
