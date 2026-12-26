import Foundation
import Combine

@MainActor
final class SupportConversationStore: ObservableObject {
    @Published private(set) var messages: [DirectChatMessage] = []
    @Published private(set) var busy = false
    @Published private(set) var canSend = false
    @Published private(set) var cursor: Int?
    @Published private(set) var status = ""
    @Published private(set) var error: String?
    private let service: any SupportConversationServing
    private let id: String
    private var pending: (id: String, text: String)?
    private var generation = UUID()
    @Published private(set) var accountRevision = 0

    init(id: String, service: any SupportConversationServing) {
        self.id = id; self.service = service
        service.setAccountChangeHandler { [weak self] in self?.clearPrivateState() }
    }
    func clearPrivateState() {
        generation = UUID(); messages = []; pending = nil; cursor = nil
        canSend = false; status = ""; error = nil; busy = false; accountRevision += 1
    }
    private func update(_ page: SupportConversationPage, older: Bool = false) {
        canSend = page.canSend; status = page.status; cursor = page.cursor
        if older {
            let ids = Set(messages.map(\.id))
            messages = page.messages.filter { !ids.contains($0.id) } + messages
        } else { messages = page.messages }
    }
    func load(older: Bool = false) async {
        guard !busy, !older || cursor != nil else { return }
        busy = true; error = nil
        let identity = generation
        defer { if identity == generation { busy = false } }
        do {
            let page = try await service.messages(id: id, cursor: older ? cursor : nil)
            guard identity == generation else { return }
            update(page, older: older)
        }
        catch is CancellationError { if identity == generation { canSend = false; messages = []; cursor = nil } }
        catch {
            guard identity == generation else { return }
            // A reassignment can revoke access. Never leave an old transcript visible after failure.
            canSend = false; messages = []; cursor = nil; self.error = ChatFailurePresentation.message(for: error)
        }
    }
    func send(text: String) async -> Bool {
        guard !busy, canSend else { return false }
        busy = true; error = nil
        let identity = generation
        defer { if identity == generation { busy = false } }
        if pending?.text != text { pending = (UUID().uuidString, text) }
        guard let pending else { return false }
        do {
            try await service.send(id: id, messageID: pending.id, text: text)
            guard identity == generation else { return false }
            self.pending = nil
            do {
                let page = try await service.messages(id: id, cursor: nil)
                guard identity == generation else { return false }
                update(page)
            } catch {
                guard identity == generation else { return false }
                // Reading can fail after reassignment, so do not retain a revoked transcript.
                canSend = false; messages = []; cursor = nil
                self.error = AppLocalized.text("support.summary.sent_refresh", fallback: "Message sent. The conversation could not be refreshed. Reload it.")
            }
            return true
        } catch is CancellationError { if identity == generation { canSend = false; messages = []; cursor = nil }; return false }
        catch {
            guard identity == generation else { return false }
            canSend = false; messages = []; cursor = nil; self.error = ChatFailurePresentation.message(for: error); return false
        }
    }
}
