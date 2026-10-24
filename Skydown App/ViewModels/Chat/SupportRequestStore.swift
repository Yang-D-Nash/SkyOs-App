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

    init(service: any SupportRequestServing, queue: Bool, assigned: Bool = false) {
        self.service = service; self.queue = queue; self.assigned = assigned
    }
    private func perform(_ work: () async throws -> Void) async -> Bool {
        guard !busy else { return false }
        busy = true; error = nil
        defer { busy = false }
        do { try await work(); return true }
        catch is CancellationError { return false }
        catch { self.error = error.localizedDescription; return false }
    }
    func load() async {
        _ = await perform { items = try await service.list(queue: queue, assigned: assigned); loaded = true }
    }
    func create(title: String, body: String, live: Bool) async -> Bool {
        await perform {
            if pending?.title != title || pending?.body != body || pending?.live != live {
                pending = (UUID().uuidString, title, body, live)
            }
            guard let pending else { return }
            try await service.create(id: pending.id, title: title, body: body, live: live)
            // Keep the same ID until the refreshed receipt is visible after ambiguous failure.
            items = try await service.list(queue: queue, assigned: assigned)
            self.pending = nil; loaded = true
        }
    }
    func change(_ action: String, item: SupportRequestItem, targetUid: String? = nil) async {
        _ = await perform {
            try await service.change(action: action, item: item, targetUid: targetUid)
            items = try await service.list(queue: queue, assigned: assigned)
        }
    }
}
