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
    @Published private(set) var readWarning: String?
    private var revision = 0
    private var generation = 0
    private var sessionID: UUID?
    private var active = true
    private var accountIsCurrent: () -> Bool = { true }
    private var pendingTarget: (generation: Int, target: AppNotificationTarget)?
    private var savedPreferences = ["chats": false, "orders": false, "support": false]
    var hasUnsavedPreferences: Bool { preferences != savedPreferences }
    func discardPreferences() { guard !busy, isCurrentSession else { return }; preferences = savedPreferences; error = nil; feedback = nil }
    private let service: any AppNotificationServing
    init(service: any AppNotificationServing) { self.service = service }
    var isCurrentSession: Bool { active && accountIsCurrent() }
    func bindSession(id: UUID, isCurrent: @escaping () -> Bool) {
        if sessionID != id || !active { invalidate(); sessionID = id }
        accountIsCurrent = isCurrent; active = true
    }
    func invalidate() {
        generation += 1; active = false; busy = false; loaded = false; enabled = false
        items = []; preferences = ["chats": false, "orders": false, "support": false]
        savedPreferences = preferences; revision = 0; before = nil; error = nil; feedback = nil
        cancelPendingTarget()
    }
    private func isCurrent(_ token: Int) -> Bool { token == generation && isCurrentSession }
    private func perform(_ body: (Int) async throws -> Void) async {
        guard !busy, isCurrentSession, !Task.isCancelled else { return }
        let token = generation
        busy = true; error = nil; feedback = nil; cancelPendingTarget()
        defer { if isCurrent(token) { busy = false } }
        do { try await body(token) } catch is CancellationError {} catch {
            if isCurrent(token), !Task.isCancelled { self.error = AppLocalized.text("notifications.ui.error", fallback: "The action could not be confirmed. Refresh the inbox before trying again.") }
        }
    }
    func load(more: Bool = false) async {
        if !more && hasUnsavedPreferences { error = AppLocalized.text("notifications.status.unsaved_error", fallback: "Save or discard your category changes before reloading."); return }
        await perform { token in
            if more && before == nil { return }
            let originalDraft = preferences
            let result = try await service.load(before: more ? before : nil)
            guard isCurrent(token), !Task.isCancelled else { return }
            if more { let ids = Set(items.map(\.id)); items += result.items.filter { !ids.contains($0.id) } }
            else {
                items = result.items
                if preferences == originalDraft { preferences = result.preferences }
                savedPreferences = result.preferences; revision = result.revision
            }
            before = result.before; enabled = result.enabled; loaded = true
        }
    }
    func save() async {
        guard loaded && hasUnsavedPreferences else { return }
        await perform { token in
            let submitted = preferences
            let confirmedRevision = try await service.save(preferences: submitted, revision: revision)
            guard isCurrent(token), !Task.isCancelled else { return }
            revision = confirmedRevision; savedPreferences = submitted
            feedback = AppLocalized.text("notifications.status.saved", fallback: "Settings saved")
        }
    }
    func markRead(id: String) async {
        await perform { token in try await acknowledge(id: id, token: token) }
    }
    private func acknowledge(id: String, token: Int) async throws {
        try await service.markRead(id: id)
        guard isCurrent(token), !Task.isCancelled else { return }
        if let index = items.firstIndex(where: { $0.id == id }) { items[index].read = true }
    }
    func open(id: String) async -> AppNotificationTarget? {
        var target: AppNotificationTarget?
        await perform { token in
            let resolved = try await service.resolve(id: id)
            guard isCurrent(token), !Task.isCancelled else { return }
            do {
                try await acknowledge(id: id, token: token)
                guard isCurrent(token), !Task.isCancelled else { return }
                target = resolved
            } catch is CancellationError { throw CancellationError() }
            catch {
                guard isCurrent(token), !Task.isCancelled else { return }
                pendingTarget = (token, resolved)
                readWarning = AppLocalized.text("notifications.ui.read_warning", fallback: "You can open the destination. Only marking the notification as read could not be confirmed.")
            }
        }
        return target
    }
    func takePendingTarget() -> AppNotificationTarget? {
        defer { cancelPendingTarget() }
        guard let pendingTarget, isCurrent(pendingTarget.generation) else { return nil }
        return pendingTarget.target
    }
    func cancelPendingTarget() { pendingTarget = nil; readWarning = nil }
}
