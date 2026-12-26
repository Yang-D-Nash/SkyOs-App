import Foundation
import Combine

@MainActor
final class SupportRequestStore: ObservableObject {
    @Published private(set) var items: [SupportRequestItem] = []
    @Published private(set) var busy = false
    @Published private(set) var error: String?
    @Published private(set) var loaded = false
    private let service: any SupportRequestServing
    private let queue: Bool
    private let assigned: Bool
    private var pending: (id: String, title: String, body: String, live: Bool)?
    @Published private(set) var accountRevision = 0
    private var generation = UUID()

    init(service: any SupportRequestServing, queue: Bool, assigned: Bool = false) {
        self.service = service; self.queue = queue; self.assigned = assigned
        service.setAccountChangeHandler { [weak self] in self?.clearPrivateState() }
    }
    func clearPrivateState() {
        generation = UUID(); items = []; pending = nil; busy = false; loaded = false; error = nil
        accountRevision += 1
    }
    private func perform(_ work: () async throws -> Void) async -> Bool {
        guard !busy else { return false }
        busy = true; error = nil
        let identity = generation
        defer { if identity == generation { busy = false } }
        do { try await work(); return identity == generation }
        catch is CancellationError { return false }
        catch { if identity == generation { self.error = ChatFailurePresentation.message(for: error) }; return false }
    }
    func load() async {
        let identity = generation
        _ = await perform {
            let result = try await service.list(queue: queue, assigned: assigned)
            guard identity == generation else { return }
            items = result; loaded = true
        }
    }
    func create(title: String, body: String, live: Bool) async -> Bool {
        let identity = generation
        return await perform {
            if pending?.title != title || pending?.body != body || pending?.live != live {
                pending = (UUID().uuidString, title, body, live)
            }
            guard let pending else { return }
            try await service.create(id: pending.id, title: title, body: body, live: live)
            guard identity == generation else { return }
            // The write is acknowledged. A separate read failure must not ask for another creation.
            self.pending = nil
            do {
                let result = try await service.list(queue: queue, assigned: assigned)
                guard identity == generation else { return }
                items = result; loaded = true
            } catch {
                guard identity == generation else { return }
                self.error = AppLocalized.text("support.experience.request_sent", fallback: "Request sent. The list could not be refreshed. Reload it.")
            }
        }
    }
    func change(_ action: String, item: SupportRequestItem, targetUid: String? = nil) async {
        let identity = generation
        _ = await perform {
            try await service.change(action: action, item: item, targetUid: targetUid)
            guard identity == generation else { return }
            let result = try await service.list(queue: queue, assigned: assigned)
            guard identity == generation else { return }
            items = result
        }
    }
}
