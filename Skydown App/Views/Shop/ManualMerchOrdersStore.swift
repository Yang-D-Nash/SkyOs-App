import Foundation
import Combine
import FirebaseAuth

@MainActor
final class ManualMerchOrdersStore: ObservableObject {
    typealias Entry = ManualMerchOrderEntry
    @Published private(set) var entries: [Entry] = []
    @Published var search = ""
    @Published private(set) var hasMore = false
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var failedRequestWasAppend = false
    private var lastDocument: ManualMerchOrderCursor?
    private let repository: any ManualMerchOrderListing
    private var authListener: AuthStateDidChangeListenerHandle?
    private var accountID: String?
    private var generation = UUID()

    init(repository: (any ManualMerchOrderListing)? = nil) {
        self.repository = repository ?? FirebaseManualMerchOrderRepository()
        accountID = Auth.auth().currentUser?.uid
        authListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            let uid = user?.uid
            Task { @MainActor [weak self] in
                guard let self, Auth.auth().currentUser?.uid == uid, self.accountID != uid else { return }
                self.accountID = uid
                self.generation = UUID()
                self.entries = []
                self.lastDocument = nil
                self.hasMore = false
                self.isLoading = false
                self.search = ""
                self.errorMessage = "Konto geändert. Bestellungen neu laden."
                self.failedRequestWasAppend = false
            }
        }
    }

    deinit {
        if let authListener { Auth.auth().removeStateDidChangeListener(authListener) }
    }
    var filteredEntries: [Entry] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return entries.filter { query.isEmpty || $0.id.localizedStandardContains(query) || $0.customer.localizedStandardContains(query) }
    }

    func load(append: Bool = false) async {
        guard !isLoading else { return }
        guard let uid = Auth.auth().currentUser?.uid else {
            generation = UUID(); entries = []; lastDocument = nil; hasMore = false
            failedRequestWasAppend = false
            errorMessage = "Bitte anmelden."; return
        }
        if accountID != uid {
            accountID = uid; generation = UUID(); entries = []; lastDocument = nil; hasMore = false
        }
        let requestGeneration = generation
        isLoading = true
        errorMessage = nil
        failedRequestWasAppend = false
        defer { if generation == requestGeneration { isLoading = false } }
        do {
            let page = try await repository.fetchPage(after: append ? lastDocument : nil)
            guard generation == requestGeneration, Auth.auth().currentUser?.uid == uid else { return }
            let existing = append ? entries : []
            let ids = Set(existing.map(\.id))
            entries = existing + page.entries.filter { !ids.contains($0.id) }
            lastDocument = page.nextCursor
            hasMore = page.hasMore
        } catch {
            guard generation == requestGeneration, Auth.auth().currentUser?.uid == uid else { return }
            if !append { entries = []; lastDocument = nil; hasMore = false }
            errorMessage = error.localizedDescription
            failedRequestWasAppend = append
        }
    }

    func retryLastLoad() async {
        await load(append: failedRequestWasAppend)
    }
}
