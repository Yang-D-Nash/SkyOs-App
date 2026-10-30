import Foundation
import Combine

@MainActor
final class DirectChatStore: ObservableObject {
    @Published private(set) var profile: DirectChatProfile?
    @Published private(set) var chats: [DirectChatSummary] = []
    @Published private(set) var messages: [DirectChatMessage] = []
    @Published private(set) var busy = false
    @Published private(set) var sending = false
    @Published private(set) var ready = false
    @Published private(set) var error: String?
    @Published private(set) var inboxCursor: String?
    @Published private(set) var messageCursor: String?
    @Published private(set) var selectedID: String?
    @Published private(set) var liveConnected = false
    @Published private(set) var liveError: String?
    @Published private(set) var drafts: [String: String] = [:]

    func updateDraft(chatID: String, text: String) {
        // In-memory only; composer enforces send length without truncating a pasted draft.
        drafts[chatID] = text
        if text.isEmpty { drafts.removeValue(forKey: chatID) }
    }

    func clearDraft(chatID: String, ifMatching text: String) {
        if drafts[chatID] == text { drafts.removeValue(forKey: chatID) }
    }
    private let service: any DirectChatServing
    private let liveService: (any DirectChatLiveServing)?
    private var observations: [any DirectChatObservation] = []
    private var observationGeneration = UUID()
    private var connectionTimeout: Task<Void, Never>?
    private var liveMessagesRevision = 0
    private var liveInboxRevision = 0
    private var pendingSend: (chatID: String, text: String, id: String)?

    init(service: any DirectChatServing, liveService: (any DirectChatLiveServing)? = nil) {
        self.service = service
        self.liveService = liveService
    }

    func stopLive() {
        connectionTimeout?.cancel()
        connectionTimeout = nil
        observationGeneration = UUID()
        observations.forEach { $0.cancel() }
        observations = []
        liveConnected = false
    }

    func startLive(chat: DirectChatSummary? = nil) {
        stopLive()
        guard profile != nil, let liveService else { return }
        liveError = nil
        let generation = observationGeneration
        connectionTimeout = Task { [weak self] in
            do { try await Task.sleep(for: .seconds(15)) } catch { return }
            guard let self, observationGeneration == generation, !liveConnected else { return }
            stopLive()
            liveError = "Live-Verbindung dauert zu lange. Bitte prüfe dein Netz und verbinde erneut."
        }
        observations.append(liveService.watchInbox { [weak self] result in
            guard let self, observationGeneration == generation else { return }
            switch result {
            case .success(let page):
                liveInboxRevision += 1
                chats = page.items
                inboxCursor = page.cursor
                if chat == nil || chat?.status != "active" { liveConnected = true }
                if let chat, let current = chats.first(where: { $0.id == chat.id }), current.status != "active" {
                    observations.dropFirst().forEach { $0.cancel() }
                    liveConnected = false
                    messages = []
                    messageCursor = nil
                }
            case .failure:
                connectionTimeout?.cancel()
                chats = []
                messages = []
                liveConnected = false
                liveError = "Live-Verbindung unterbrochen. Bitte erneut verbinden oder manuell aktualisieren."
                observations.forEach { $0.cancel() }
            }
        })
        guard let chat, chat.status == "active", selectedID == chat.id else { return }
        observations.append(liveService.watchMessages(chatID: chat.id) { [weak self] result in
            guard let self, observationGeneration == generation, selectedID == chat.id else { return }
            switch result {
            case .success(let page):
                liveMessagesRevision += 1
                // Keep older paged history; overwrite matching IDs with server timestamps.
                let ids = Set(page.items.map(\.id))
                let oldest = page.items.first?.sentAt
                let older = messages.filter { message in
                    !ids.contains(message.id) && oldest.map { message.sentAt < $0 } == true
                }
                messages = older + page.items
                if older.isEmpty { messageCursor = page.cursor }
                liveConnected = true
                liveError = nil
            case .failure:
                connectionTimeout?.cancel()
                messages = []
                messageCursor = nil
                liveConnected = false
                liveError = "Nachrichten sind live nicht erreichbar. Bitte erneut verbinden."
            }
        })
    }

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
            if profile != nil { try await reloadInbox() }
            ready = true
        }
    }

    private func reloadInbox() async throws {
        let revision = liveInboxRevision
        let page = try await service.inbox(cursor: nil)
        guard revision == liveInboxRevision else { return }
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

    func prepareRequest() { if !busy { error = nil } }

    func request(handle: String) async -> Bool {
        if let issue = DirectChatRecipient.issue(handle, ownHandle: profile?.handle) { error = issue; return false }
        return await perform {
            try await service.request(handle: DirectChatRecipient.normalized(handle))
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
            guard chat.status == "active" else { messages = []; messageCursor = nil; return }
            let revision = liveMessagesRevision
            let page = try await service.messages(chatID: chat.id, cursor: older ? messageCursor : nil)
            guard selectedID == chat.id else { return }
            if !older && revision != liveMessagesRevision { return }
            if older {
                let existing = Set(messages.map(\.id))
                messages = page.items.filter { !existing.contains($0.id) } + messages
            } else { messages = page.items }
            messageCursor = page.cursor
        }
    }

    func send(chat: DirectChatSummary, text: String) async -> Bool {
        await perform {
            sending = true
            defer { sending = false }
            // Keep the same id after a timeout; do not duplicate a committed send on retry.
            if pendingSend?.chatID != chat.id || pendingSend?.text != text {
                pendingSend = (chat.id, text, UUID().uuidString)
            }
            guard let pendingSend else { return }
            let confirmedID = try await service.send(chatID: chat.id, text: text, messageID: pendingSend.id)
            // Only show as sent after server acknowledgement. A failing follow-up
            // read must not turn an already committed message into a send failure.
            // Keep older loaded history instead of replacing it with the latest page.
            let acknowledgedAt = Date()
            if selectedID == chat.id, !messages.contains(where: { $0.id == confirmedID }) {
                messages.append(DirectChatMessage(id: confirmedID, text: text,
                                                  own: true, sentAt: acknowledgedAt))
            }
            if let index = chats.firstIndex(where: { $0.id == chat.id }) {
                let current = chats[index]
                chats[index] = DirectChatSummary(id: current.id, peer: current.peer,
                    status: current.status, incoming: current.incoming, updatedAt: acknowledgedAt)
                chats.sort { $0.updatedAt > $1.updatedAt }
            }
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
