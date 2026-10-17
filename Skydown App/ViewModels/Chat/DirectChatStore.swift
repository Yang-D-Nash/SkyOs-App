import Foundation
import Combine

@MainActor
final class DirectChatStore: ObservableObject {
    @Published private(set) var profile: DirectChatProfile?
    @Published private(set) var chats: [DirectChatSummary] = []
    @Published private(set) var messages: [DirectChatMessage] = []
    @Published private(set) var busy = false
    @Published private(set) var ready = false
    @Published private(set) var error: String?
    @Published private(set) var inboxCursor: String?
    @Published private(set) var messageCursor: String?
    @Published private(set) var selectedID: String?
    private let service: any DirectChatServing
    private var pendingSend: (chatID: String, text: String, id: String)?

    init(service: any DirectChatServing) { self.service = service }

    private func perform(_ operation: () async throws -> Void) async -> Bool {
        guard !busy else { return false }
        busy = true
        error = nil
        defer { busy = false }
        do {
            try await operation()
            return true
        } catch is CancellationError {
            return false
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }

    func load() async {
        _ = await perform {
            profile = try await service.profile()
            ready = true
            if profile != nil { try await reloadInbox() }
        }
    }

    private func reloadInbox() async throws {
        let page = try await service.inbox(cursor: nil)
        chats = page.items.sorted { $0.updatedAt > $1.updatedAt }
        inboxCursor = page.cursor
    }

    func moreChats() async {
        guard let inboxCursor else { return }
        _ = await perform {
            let page = try await service.inbox(cursor: inboxCursor)
            let existing = Set(chats.map(\.id))
            chats += page.items.filter { !existing.contains($0.id) }
            chats.sort { $0.updatedAt > $1.updatedAt }
            self.inboxCursor = page.cursor
        }
    }

    func setup(handle: String, name: String) async {
        _ = await perform {
            try await service.setup(handle: handle, name: name)
            profile = try await service.profile()
            try await reloadInbox()
        }
    }

    func request(handle: String) async -> Bool {
        await perform {
            try await service.request(handle: handle)
            try await reloadInbox()
        }
    }

    func open(_ chat: DirectChatSummary, older: Bool = false) async {
        _ = await perform {
            if selectedID != chat.id {
                selectedID = chat.id
                messages = []
                messageCursor = nil
            }
            let page = try await service.messages(chatID: chat.id, cursor: older ? messageCursor : nil)
            if older {
                let existing = Set(messages.map(\.id))
                messages = page.items.filter { !existing.contains($0.id) } + messages
            } else { messages = page.items }
            messageCursor = page.cursor
        }
    }

    func send(chat: DirectChatSummary, text: String) async -> Bool {
        await perform {
            // Keep the same id after a timeout; do not duplicate a committed send on retry.
            if pendingSend?.chatID != chat.id || pendingSend?.text != text {
                pendingSend = (chat.id, text, UUID().uuidString)
            }
            guard let pendingSend else { return }
            try await service.send(chatID: chat.id, text: text, messageID: pendingSend.id)
            let page = try await service.messages(chatID: chat.id, cursor: nil)
            messages = page.items
            messageCursor = page.cursor
            self.pendingSend = nil
        }
    }

    func act(_ action: String, chat: DirectChatSummary, reason: String? = nil) async -> Bool {
        await perform {
            try await service.act(action, chatID: chat.id, reason: reason)
            try await reloadInbox()
            if action == "block" || action == "report" { messages = [] }
        }
    }
}
