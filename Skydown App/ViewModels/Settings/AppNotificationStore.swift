import Foundation
import Combine

@MainActor
final class AppNotificationStore: ObservableObject {
    @Published private(set) var items: [AppNotificationItem] = []
    @Published var preferences = ["chats": false, "orders": false, "support": false]
    @Published private(set) var busy = false
    @Published private(set) var loaded = false
    @Published private(set) var enabled = false
    @Published private(set) var error: String?
    @Published private(set) var before: String?
    @Published private(set) var feedback: String?
    private var revision = 0
    private var savedPreferences = ["chats": false, "orders": false, "support": false]
    var hasUnsavedPreferences: Bool { preferences != savedPreferences }
    func discardPreferences() { guard !busy else { return }; preferences = savedPreferences; error = nil; feedback = nil }
    private let service: any AppNotificationServing
    init(service: any AppNotificationServing) { self.service = service }
    private func perform(_ body: () async throws -> Void) async {
        guard !busy else { return }; busy = true; error = nil; feedback = nil
        defer { busy = false }
        do { try await body() } catch is CancellationError {} catch { self.error = error.localizedDescription }
    }
    func load(more: Bool = false) async {
        if !more && hasUnsavedPreferences { error = "Speichere oder verwirf zuerst deine Kategorieänderungen."; return }
        await perform {
            let result = try await service.load(before: more ? before : nil)
            if more { let ids = Set(items.map(\.id)); items += result.items.filter { !ids.contains($0.id) } }
            else { items = result.items; preferences = result.preferences; savedPreferences = result.preferences; revision = result.revision }
            before = result.before; enabled = result.enabled; loaded = true
        }
    }
    func save() async {
        guard loaded && hasUnsavedPreferences else { return }
        await perform { revision = try await service.save(preferences: preferences, revision: revision); savedPreferences = preferences; feedback = "Einstellungen gespeichert." }
    }
    func markRead(id: String) async {
        await perform {
            try await service.markRead(id: id)
            if let index = items.firstIndex(where: { $0.id == id }) { items[index].read = true }
        }
    }
    func open(id: String) async -> AppNotificationTarget? {
        var target: AppNotificationTarget?
        await perform {
            let resolved = try await service.resolve(id: id)
            try await service.markRead(id: id)
            target = resolved
            if let index = items.firstIndex(where: { $0.id == id }) { items[index].read = true }
        }
        return target
    }
}
