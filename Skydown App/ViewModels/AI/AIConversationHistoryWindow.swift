import Foundation
import Combine

/// Account-bound presentation window. Never derives deletions from missing/evicted page rows.
@MainActor
final class AIConversationHistoryWindow: ObservableObject {
    @Published private(set) var isLoading = false
    @Published private(set) var canLoadMore = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var isCached = false
    @Published private(set) var isLoadingThread = false
    @Published private(set) var canLoadOlderMessages = false
    @Published private(set) var threadError: String?
    private let reader: any AIConversationHistoryReading
    private var stop: (() -> Void)?
    private var generation = UUID()
    private var userID: String?
    private var source: AIScriptHistorySource = .bot
    private var next = AIHistoryPageRequest(sessions: nil, entries: nil)
    private var seeded = false
    private var loadingPage = false
    private var observationFailed = false
    private var sessionReads = 0
    private var entryReads = 0
    private var onPage: ((AIScriptHistoryRemoteSnapshot) -> Void)?
    private var excludedSessionIDs: Set<UUID> = []
    private var selectedSessionID: UUID?
    private var threadGeneration = UUID()
    private var threadTask: Task<Void, Never>?
    private var threadNext: AIHistoryPageRequest?
    private var threadReads = 0

    init(reader: (any AIConversationHistoryReading)? = nil) {
        self.reader = reader ?? FirestoreAIConversationHistoryReader()
    }

    deinit { stop?(); threadTask?.cancel() }

    func activate(userID: String?, source: AIScriptHistorySource,
                  onPage: @escaping (AIScriptHistoryRemoteSnapshot) -> Void) {
        stop?(); stop = nil
        threadTask?.cancel(); threadTask = nil
        selectedSessionID = nil; threadNext = nil; threadReads = 0
        threadGeneration = UUID()
        isLoadingThread = false; canLoadOlderMessages = false; threadError = nil
        generation = UUID()
        self.userID = userID
        self.source = source
        self.onPage = onPage
        seeded = false
        loadingPage = false
        observationFailed = false
        next = .init(sessions: nil, entries: nil)
        sessionReads = 0; entryReads = 0
        excludedSessionIDs = []
        canLoadMore = false; errorMessage = nil; isCached = false
        isLoading = userID != nil
        guard let userID else { return }
        let identity = generation
        stop = reader.observeRecent(userID: userID, source: source) { [weak self] result in
            Task { @MainActor [weak self] in
                guard let self, self.generation == identity else { return }
                switch result {
                case .success(let page):
                    if !self.loadingPage { self.isLoading = false }
                    self.isCached = page.isFromCache
                    // A cache callback cannot prove recovery. Clear only the listener's
                    // own error once a confirmed server snapshot arrives.
                    if !page.isFromCache && self.observationFailed {
                        self.observationFailed = false
                        self.errorMessage = nil
                    }
                    if !page.isFromCache && !self.seeded {
                        self.seeded = true
                        self.sessionReads = page.sessionReadCount
                        self.entryReads = page.entryReadCount
                        self.next = page.next
                        self.updateMore()
                    }
                    self.deliver(page.snapshot)
                case .failure:
                    self.observationFailed = true
                    if !self.loadingPage { self.isLoading = false }
                    self.errorMessage = AppLocalized.text("ai.history.load_error", fallback: "History could not be loaded. Your local history remains available.")
                }
            }
        }
    }

    /// Preserve pagination/cursor budgets on a failed older-page request.
    /// A failed listener needs explicit reattachment instead.
    func retry() async {
        guard !isLoading, !isLoadingThread else { return }
        if observationFailed || !canLoadMore { reload() }
        else { await loadMore() }
    }

    func reload() {
        guard let onPage else { return }
        let excluded = excludedSessionIDs
        let selected = selectedSessionID
        activate(userID: userID, source: source, onPage: onPage)
        excludedSessionIDs = excluded
        if let selected { selectSession(selected) }
    }

    func excludeSession(_ id: UUID) { excludedSessionIDs.insert(id) }
    func allowSession(_ id: UUID) { excludedSessionIDs.remove(id) }

    /// Opening an older chat reads its own messages, not all newer conversations first.
    func selectSession(_ id: UUID) {
        guard userID != nil, selectedSessionID != id else { return }
        threadTask?.cancel()
        selectedSessionID = id
        threadGeneration = UUID()
        threadReads = 0
        threadNext = .init(sessions: nil, entries: .init(limit: 30), sessionID: id)
        canLoadOlderMessages = true
        threadError = nil
        isLoadingThread = false
        let selection = threadGeneration
        threadTask = Task { [weak self] in
            guard let self, !Task.isCancelled, self.threadGeneration == selection else { return }
            await self.loadOlderMessages()
        }
    }

    func loadOlderMessages() async {
        guard !Task.isCancelled, !isLoadingThread, canLoadOlderMessages, let userID, var request = threadNext else { return }
        let identity = generation
        let selection = threadGeneration
        if var slice = request.entries { slice.limit = min(30, 360 - threadReads); request.entries = slice.limit > 0 ? slice : nil }
        guard request.entries != nil else { canLoadOlderMessages = false; return }
        isLoadingThread = true
        defer { if generation == identity, threadGeneration == selection { isLoadingThread = false } }
        do {
            let page = try await reader.fetchPage(userID: userID, source: source, request: request)
            guard generation == identity, threadGeneration == selection, !Task.isCancelled, !page.isFromCache else { return }
            threadReads += page.entryReadCount
            threadNext = page.next
            canLoadOlderMessages = page.next.entries != nil && threadReads < 360
            threadError = nil
            deliver(page.snapshot)
        } catch {
            guard generation == identity, threadGeneration == selection, !Task.isCancelled else { return }
            threadError = AppLocalized.text("ai.history.thread_error", fallback: "Messages could not be loaded. Please try again.")
        }
    }

    func loadMore() async {
        guard canLoadMore, !isLoading, let userID else { return }
        let identity = generation
        var request = next
        if var slice = request.sessions { slice.limit = min(slice.limit, 40 - sessionReads); request.sessions = slice.limit > 0 ? slice : nil }
        if var slice = request.entries { slice.limit = min(slice.limit, 360 - entryReads); request.entries = slice.limit > 0 ? slice : nil }
        guard !request.isEmpty else { canLoadMore = false; return }
        isLoading = true
        loadingPage = true
        defer { if generation == identity { isLoading = false; loadingPage = false } }
        do {
            let page = try await reader.fetchPage(userID: userID, source: source, request: request)
            guard generation == identity, !Task.isCancelled, !page.isFromCache else { return }
            sessionReads += page.sessionReadCount; entryReads += page.entryReadCount
            next = page.next
            updateMore()
            if !observationFailed { errorMessage = nil }
            deliver(page.snapshot)
        } catch {
            guard generation == identity, !Task.isCancelled else { return }
            errorMessage = AppLocalized.text("ai.history.load_error", fallback: "History could not be loaded. Your local history remains available.")
        }
    }

    private func updateMore() {
        canLoadMore = (next.sessions != nil && sessionReads < 40) || (next.entries != nil && entryReads < 360)
    }

    private func deliver(_ snapshot: AIScriptHistoryRemoteSnapshot) {
        onPage?(.init(sessions: snapshot.sessions.filter { !excludedSessionIDs.contains($0.id) },
                      entries: snapshot.entries.filter { $0.sessionID.map(excludedSessionIDs.contains) != true }))
    }
}
