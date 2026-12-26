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
    @Published private(set) var inboxLoaded = false
    @Published private(set) var inboxLoading = false
    @Published private(set) var error: String?
    @Published private(set) var inboxCursor: String?
    @Published private(set) var messageCursor: String?
    @Published private(set) var selectedID: String?
    @Published private(set) var liveConnected = false
    @Published private(set) var liveError: String?
    @Published private var outgoing = DirectChatOutgoingState()
    var drafts: [String: String] { outgoing.drafts }
    @Published private(set) var accountRevision = 0

    func updateDraft(chatID: String, text: String) {
        guard !retired else { return } // In-memory only; composer enforces send length without truncating a paste.
        outgoing.updateDraft(chatID: chatID, text: text)
    }

    private let service: any DirectChatServing
    private let liveService: (any DirectChatLiveServing)?
    private let connection = DirectChatLiveConnection()
    private var liveMessagesRevision = 0
    private var liveInboxRevision = 0
    @Published private(set) var sendingChatID: String?
    func unconfirmedText(chatID: String) -> String? { outgoing[chatID]?.text }
    private var operationGeneration = UUID()
    private var retired = false
    init(service: any DirectChatServing, liveService: (any DirectChatLiveServing)? = nil) {
        self.service = service
        self.liveService = liveService
        service.setAccountChangeHandler { [weak self] in self?.retire() }
    }

    func retire() { retired = true; clearPrivateState() }
    private func clearMessages() { messages = []; messageCursor = nil }
    func clearPrivateState() {
        operationGeneration = UUID()
        stopLive()
        profile = nil; chats = []; messages = []; outgoing = .init()
        sendingChatID = nil; selectedID = nil; inboxCursor = nil; messageCursor = nil
        ready = false; inboxLoaded = false; busy = false; sending = false; error = nil; liveError = nil
        accountRevision += 1
    }

    func stopLive() { inboxLoading = false; connection.stop(); liveConnected = false }
    /// A disappearing inbox must not cancel a conversation which has already connected.
    func stopLive(ifChatID chatID: String?) { if connection.owns(chatID: chatID) { stopLive() } }

    func startLive(chat: DirectChatSummary? = nil, early: Bool = false) {
        guard !retired, let profile = profile ?? (early && chat == nil ? DirectChatProfile(handle: "", name: "") : nil),
              !profile.disabled, let liveService else { stopLive(); return }
        // Appearance may precede selection; never reserve a message-less conversation scope.
        guard chat == nil || selectedID == chat?.id else { return }
        guard !connection.matches(chatID: chat?.id, status: chat?.status) else { return }
        stopLive()
        let generation = connection.begin(chatID: chat?.id, status: chat?.status)
        inboxLoading = !inboxLoaded
        liveError = nil
        connection.scheduleTimeout { [weak self] generation in
            guard let self, connection.isCurrent(generation), !liveConnected || !inboxLoaded else { return }
            stopLive()
            liveError = ready ? AppLocalized.text("chat.external.connected_late", fallback: "Connecting is taking longer than expected. Check your connection and reconnect.") : nil
        }
        let inboxObservation = liveService.watchInbox { [weak self] result in
            guard let self, connection.isCurrent(generation) else { return }
            switch result {
            case .success(let page):
                // Cached rows show at once but never count as a confirmed live connection.
                if page.cached { chats = page.items; inboxCursor = page.cursor; inboxLoaded = true; return }
                liveInboxRevision += 1
                inboxLoaded = true
                inboxLoading = false
                chats = page.items
                inboxCursor = page.cursor
                if chat == nil || chat?.status != "active" { liveConnected = true }
                if let chat, let current = chats.first(where: { $0.id == chat.id }), current.status != "active" {
                    connection.cancelMessageObservations()
                    liveConnected = false
                    clearMessages()
                }
            case .failure:
                stopLive()
                inboxLoaded = false
                chats = []; inboxCursor = nil
                clearMessages()
                liveError = ready ? AppLocalized.text("chat.external.disconnected", fallback: "The live connection was interrupted. Reconnect or refresh manually.") : nil
            }
        }
        guard connection.add(inboxObservation, generation: generation) else { return }
        guard let chat, chat.status == "active", selectedID == chat.id else { return }
        let messageObservation = liveService.watchMessages(chatID: chat.id) { [weak self] result in
            guard let self, connection.isCurrent(generation), selectedID == chat.id else { return }
            switch result {
            case .success(let page):
                if page.cached && !messages.isEmpty { return }
                liveMessagesRevision += 1
                // Keep older paged history; overwrite matching IDs with server timestamps.
                let ids = Set(page.items.map(\.id))
                let oldest = page.items.first?.sentAt
                let older = messages.filter { message in
                    !ids.contains(message.id) && oldest.map { message.sentAt < $0 } == true
                }
                messages = older + page.items
                if older.isEmpty { messageCursor = page.cursor }
                if !page.cached {
                    liveConnected = true; liveError = nil
                    outgoing.reconcile(chatID: chat.id, messages: page.items)
                }
            case .failure:
                stopLive()
                clearMessages()
                liveError = AppLocalized.text("chat.external.transcript", fallback: "Live messages are unavailable. Reconnect to load them again.")
            }
        }
        connection.add(messageObservation, generation: generation)
    }

    private func perform(_ operation: () async throws -> Void) async -> Bool {
        guard !retired, !busy else { return false }
        busy = true
        error = nil
        let generation = operationGeneration
        defer { if generation == operationGeneration { busy = false } }
        do {
            try await operation()
            return generation == operationGeneration
        } catch is CancellationError {
            return false
        } catch {
            guard generation == operationGeneration else { return false }
            self.error = ChatFailurePresentation.message(for: error)
            return false
        }
    }

    /// Same-login RAM state can be presented immediately; explicit reload remains available.
    func loadIfNeeded() async { if !ready { await load() } }
    func load() async {
        let identity = operationGeneration
        // A remembered own profile opens Chats at once; the server check runs without blocking taps or sends.
        if !retired, profile == nil, let cached = service.cachedProfile(), !cached.disabled {
            profile = cached; error = nil; ready = true; if liveService != nil { startLive() }
            if let loaded = try? await service.profile(), !retired, identity == operationGeneration { applyProfile(loaded) }
            return
        }
        _ = await perform {
            // Inbox listener runs alongside the profile call (rules authorize it); an early denial stays silent.
            if liveService != nil, profile == nil { startLive(early: true) }
            let loaded = try await service.profile()
            guard identity == operationGeneration else { return }
            applyProfile(loaded)
            // The foreground listener supplies the first authorized page; no duplicate callable inbox read.
            if let loaded, !loaded.disabled, liveService == nil { try await reloadInbox() }
            guard identity == operationGeneration else { return }
            ready = true
        }
    }

    private func applyProfile(_ loaded: DirectChatProfile?) { // A missing or disabled profile closes the chat surface.
        profile = loaded
        guard loaded == nil || loaded?.disabled == true else { return }
        stopLive(); chats = []; messages = []; selectedID = nil; inboxCursor = nil; messageCursor = nil; inboxLoaded = false
    }

    private func reloadInbox() async throws {
        let identity = operationGeneration
        let revision = liveInboxRevision
        let page = try await service.inbox(cursor: nil)
        guard identity == operationGeneration, revision == liveInboxRevision else { return }
        chats = page.items.sorted { $0.updatedAt > $1.updatedAt }; inboxCursor = page.cursor
        inboxLoaded = true; inboxLoading = false
    }

    /// Explicit manual fallback stays behind the existing metered server endpoint.
    func refreshInbox() async {
        guard ready, profile != nil, profile?.disabled != true else { return }
        _ = await perform { try await reloadInbox() }
    }

    func moreChats() async {
        let identity = operationGeneration
        guard let inboxCursor else { return }
        _ = await perform {
            let page = try await service.inbox(cursor: inboxCursor)
            guard identity == operationGeneration else { return }
            let existing = Set(chats.map(\.id))
            chats = (chats + page.items.filter { !existing.contains($0.id) }).sorted { $0.updatedAt > $1.updatedAt }
            self.inboxCursor = page.cursor
        }
    }

    func setup(handle: String, name: String) async {
        let identity = operationGeneration
        _ = await perform {
            try await service.setup(handle: handle, name: name)
            guard identity == operationGeneration else { return }
            let loaded = try await service.profile()
            guard identity == operationGeneration else { return }
            profile = loaded
            if let loaded, !loaded.disabled, liveService == nil { try await reloadInbox() }
            ready = true
        }
    }

    func prepareRequest() { if !busy { error = nil } }

    func request(handle: String) async -> Bool {
        let identity = operationGeneration
        if let issue = DirectChatRecipient.issue(handle, ownHandle: profile?.handle) { error = issue; return false }
        return await perform {
            try await service.request(handle: DirectChatRecipient.normalized(handle))
            guard identity == operationGeneration else { return }
            // The write is acknowledged. A failed list refresh is not a failed request.
            do { try await reloadInbox() }
            catch { if identity == operationGeneration { self.error = "Anfrage gesendet. Die Chatliste konnte noch nicht aktualisiert werden. Bitte aktualisiere die Liste." } }
        }
    }

    func open(_ chat: DirectChatSummary, older: Bool = false) async {
        guard !retired else { return } // Selecting is local; a running check or send must not swallow the tap.
        if older { await refreshMessages(chat, older: true); return }
        if selectedID != chat.id {
            selectedID = chat.id
            clearMessages()
        }
        if chat.status != "active" { clearMessages() }
        // Realtime supplies the first authorized page; no duplicate metered message read.
        if liveService != nil { startLive(chat: chat); return }
        await refreshMessages(chat)
    }
    func refreshMessages(_ chat: DirectChatSummary, older: Bool = false) async {
        guard selectedID == chat.id else { return }
        let identity = operationGeneration
        _ = await perform {
            guard chat.status == "active" else { clearMessages(); return }
            let revision = liveMessagesRevision
            let page = try await service.messages(chatID: chat.id, cursor: older ? messageCursor : nil)
            guard identity == operationGeneration, selectedID == chat.id else { return }
            if !older && revision != liveMessagesRevision { return }
            if older {
                let existing = Set(messages.map(\.id))
                messages = page.items.filter { !existing.contains($0.id) } + messages
            } else { messages = page.items }
            messageCursor = page.cursor
            outgoing.reconcile(chatID: chat.id, messages: page.items)
        }
    }

    func send(chat: DirectChatSummary, text: String) async -> Bool {
        guard selectedID == chat.id, chat.status == "active",
              outgoing[chat.id]?.text == nil || outgoing[chat.id]?.text == text else { return false }
        guard DirectChatSendAttempt.canSend(text) else {
            error = AppLocalized.text("chat.composer.invalid_message", fallback: "Check the message length and remove unsupported characters.")
            return false
        }
        let identity = operationGeneration
        let completed = await perform {
            sending = true
            sendingChatID = chat.id
            defer { if identity == operationGeneration { sending = false; sendingChatID = nil } }
            // Keep the same id after a timeout; do not duplicate a committed send on retry.
            let pending = outgoing.begin(chatID: chat.id, text: text)
            let confirmedID: String
            do { confirmedID = try await service.send(chatID: chat.id, text: text, messageID: pending.id) }
            catch {
                if error is CancellationError { throw error }
                // The composer owns the retained failure, not a global alert on a different chat.
                return
            }
            guard identity == operationGeneration else { return }
            let next = pending.projection(chatID: chat.id, confirmedID: confirmedID, selectedID: selectedID,
                                          messages: messages, chats: chats, at: Date())
            messages = next.messages; chats = next.chats
            outgoing.confirm(chatID: chat.id, attempt: pending)
        }
        return completed && outgoing[chat.id] == nil
    }

    func act(_ action: String, chat: DirectChatSummary, reason: String? = nil) async -> Bool {
        let identity = operationGeneration
        return await perform {
            try await service.act(action, chatID: chat.id, reason: reason)
            guard identity == operationGeneration else { return }
            try await reloadInbox()
            guard identity == operationGeneration else { return }
            if action == "block" || action == "report" { messages = [] }
        }
    }
}
