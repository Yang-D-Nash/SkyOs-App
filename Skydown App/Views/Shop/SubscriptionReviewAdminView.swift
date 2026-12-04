import SwiftUI
import FirebaseAuth
import FirebaseFirestore

private struct SubscriptionReviewEntry: Identifiable {
    let id: String
    let data: [String: Any]
    var receivedAt: Date? { (data["receivedAt"] as? Timestamp)?.dateValue() }
    var mode: Bool? { data["livemode"] as? Bool }
    var record: OwnerReviewRecord { .init(id: id, values: data.compactMapValues { $0 as? String }, mode: mode) }
}

@MainActor
private final class SubscriptionReviewReader: ObservableObject {
    @Published private(set) var entries: [SubscriptionReviewEntry] = []
    @Published private(set) var loading = false
    @Published private(set) var failed = false
    @Published private(set) var hasMore = false
    private var cursor: DocumentSnapshot?
    private var generation = UUID()
    private let ownerRevision = OwnerSessionContext.revision
    private var ownerObserver: NSObjectProtocol?
    private let collection: String
    private let dateField: String

    init(collection: String = "aiSubscriptionReview", dateField: String = "receivedAt") {
        self.collection = collection
        self.dateField = dateField
        ownerObserver = OwnerSessionContext.observe { [weak self] in self?.reset(); self?.failed = true }
    }
    deinit { if let ownerObserver { NotificationCenter.default.removeObserver(ownerObserver) } }

    func reset() {
        generation = UUID()
        entries = []
        loading = false
        failed = false
        hasMore = false
        cursor = nil
    }

    func load(ownerUID: String, more: Bool = false) async {
        guard !loading, ownerRevision == OwnerSessionContext.revision, Auth.auth().currentUser?.uid == ownerUID else { return }
        guard !more || hasMore else { return }
        let attempt = UUID()
        generation = attempt
        loading = true
        failed = false
        // Never display stale results as if a failed refresh had succeeded.
        if !more { entries = []; cursor = nil; hasMore = false }
        do {
            var query: Query = Firestore.firestore().collection(collection)
                .order(by: dateField, descending: true).order(by: FieldPath.documentID()).limit(to: 100)
            if more, let cursor { query = query.start(afterDocument: cursor) }
            let snapshot = try await query.getDocuments(source: .server)
            guard generation == attempt, Auth.auth().currentUser?.uid == ownerUID else { return }
            let known = Set(entries.map(\.id))
            entries += snapshot.documents.filter { !known.contains($0.documentID) }
                .map { SubscriptionReviewEntry(id: $0.documentID, data: $0.data()) }
            cursor = snapshot.documents.last ?? cursor
            hasMore = snapshot.documents.count == 100
        } catch {
            guard generation == attempt, Auth.auth().currentUser?.uid == ownerUID else { return }
            failed = true
        }
        guard generation == attempt else { return }
        loading = false
    }
}

/// Uses the same bounded server reader, but never offers SMTP retry or financial mutation.
@MainActor
struct ProjectNotificationAdminView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var authManager: AuthManager
    @StateObject private var reader = SubscriptionReviewReader(collection: "projectInquiryOutbox", dateField: "createdAt")
    @State private var search = ""
    @State private var window = OwnerReviewWindow()

    private var ownerUID: String? {
        authManager.userSession?.isPlatformOwner == true ? authManager.userSession?.id : nil
    }
    private func copy(_ key: String, _ fallback: String) -> String {
        AppLocalized.text("project.outbox.\(key)", fallback: fallback)
    }

    var body: some View {
        Group {
            if let uid = ownerUID {
                List {
                    Section {
                        SkydownCinemaHorizon(colorScheme: colorScheme, world: .administration)
                        SkydownWorkspaceHeader(section: "Owner · Nur lesen", title: copy("title", "Project notifications"),
                            message: copy("notice", "Read-only notification queue. SMTP acceptance is not proof of inbox delivery. Unknown outcomes require review, not blind resending."), colorScheme: colorScheme)
                        SkydownBrandActionButton(title: AppLocalized.text("billing.review.refresh", fallback: "Reload"),
                            accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme, role: .muted,
                            isEnabled: !reader.loading, isLoading: reader.loading) {
                            Task { await reader.load(ownerUID: uid) }
                        }
                    }
                    if reader.loading {
                        SkydownStatePanel(title: AppLocalized.text("feedback.state.loading", fallback: "Loading"),
                            message: AppLocalized.text("billing.review.loading", fallback: "Loading review records…"),
                            colorScheme: colorScheme, isLoading: true)
                    }
                    if reader.failed {
                        SkydownStatePanel(title: AppLocalized.text("feedback.state.error", fallback: "Error"),
                            message: AppLocalized.text("billing.review.error", fallback: "Records could not be loaded. Check access and connection."),
                            colorScheme: colorScheme, tone: .error)
                    }
                    let entries = reader.entries.filter { $0.record.matches(query: search, environment: "all", projectOutbox: true) }
                    Text(String(format: AppLocalized.text("owner.review.match_count", fallback: "%d matches · %d loaded"), entries.count, reader.entries.count))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                    Text(AppLocalized.text("owner.review.search.scope", fallback: "Search covers loaded records only."))
                        .font(AppTypography.bodyCaption).foregroundStyle(.secondary)
                    if entries.isEmpty && !reader.loading && !reader.failed {
                        Text(copy("empty", "No matches among the loaded notification jobs."))
                    }
                    ForEach(window.visibleRange(entries.count).map { entries[$0] }) { entry in
                        OwnerReviewRecordCard(record: entry.record, projectOutbox: true,
                            date: (entry.data["createdAt"] as? Timestamp)?.dateValue(),
                            due: (entry.data["dueAt"] as? Timestamp)?.dateValue(), attempts: (entry.data["attempts"] as? NSNumber)?.intValue,
                            expanded: Binding(get: { window.expanded.contains(entry.id) }, set: { value in
                                if value != window.expanded.contains(entry.id) { window.toggle(entry.id) }
                            }))
                            .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                            .listRowBackground(Color.clear).listRowSeparator(.hidden)
                    }
                    if window.pageCount(entries.count) > 1 {
                        SkydownPageControls(page: Binding(get: { window.currentPage(entries.count) },
                            set: { window.move($0, total: entries.count) }), pageCount: window.pageCount(entries.count))
                    }
                    if reader.hasMore && !reader.loading {
                        Button(AppLocalized.text("billing.review.more", fallback: "Load older records")) {
                            Task { await reader.load(ownerUID: uid, more: true) }
                        }.frame(minHeight: SkydownActionTokens.minimumTarget)
                    }
                }
                .searchable(text: $search, prompt: AppLocalized.text("billing.review.search", fallback: "Search loaded references"))
                .onChange(of: search) { _, _ in window.move(0, total: entriesCount) }
                .onChange(of: reader.loading) { _, loading in
                    if !loading { window.reconcile(loadedIDs: reader.entries.map(\.id), filteredCount: entriesCount) }
                }
                .onChange(of: reader.entries.map(\.id)) { _, ids in
                    if !reader.loading { window.reconcile(loadedIDs: ids, filteredCount: entriesCount) }
                }
            } else {
                Text(AppLocalized.text("billing.review.owner_only", fallback: "Only the owner can view these records."))
            }
        }
        .navigationTitle(copy("title", "Project notifications"))
        .scrollContentBackground(.hidden)
        .background(SkydownScreenBackground(colorScheme: colorScheme, world: .administration))
        .navigationBarTitleDisplayMode(.inline)
        .skydownNavigationChrome(colorScheme: colorScheme)
        .task(id: ownerUID) {
            reader.reset()
            search = ""
            window = OwnerReviewWindow()
            if let uid = ownerUID { await reader.load(ownerUID: uid) }
        }
        .onDisappear { reader.reset() }
    }

    private var entriesCount: Int { reader.entries.filter { $0.record.matches(query: search, environment: "all", projectOutbox: true) }.count }
}

/// Read-only, owner-gated inspection; no financial changes or provider links/actions.
@MainActor
struct SubscriptionReviewAdminView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var authManager: AuthManager
    @StateObject private var reader = SubscriptionReviewReader()
    @State private var search = ""
    @State private var modeFilter = "all"
    @State private var window = OwnerReviewWindow()

    private var ownerUID: String? {
        authManager.userSession?.isPlatformOwner == true ? authManager.userSession?.id : nil
    }
    private func copy(_ key: String, _ fallback: String) -> String {
        AppLocalized.text("billing.review.\(key)", fallback: fallback)
    }

    var body: some View {
        Group {
            if let uid = ownerUID {
                List {
                    Section {
                        SkydownCinemaHorizon(colorScheme: colorScheme, world: .administration)
                        SkydownWorkspaceHeader(section: "Owner · Nur lesen", title: copy("title", "Payment review"),
                            message: copy("notice", "Read-only: up to 100 recent review records. These are not automatically refunds, cancellations or resolved cases."), colorScheme: colorScheme)
                        SkydownEditorChoiceField(label: copy("filter.title", "Payment environment"), selection: $modeFilter,
                            choices: [SkydownEditorChoice(id: "all", title: copy("filter.all", "All environments")),
                                SkydownEditorChoice(id: "live", title: copy("filter.live", "Live only")),
                                SkydownEditorChoice(id: "test", title: copy("filter.test", "Test only")),
                                SkydownEditorChoice(id: "unknown", title: copy("filter.unknown", "Unknown environment"))],
                            colorScheme: colorScheme)
                        SkydownBrandActionButton(title: copy("refresh", "Reload"), accent: AppColors.accent(for: colorScheme),
                            colorScheme: colorScheme, role: .muted, isEnabled: !reader.loading, isLoading: reader.loading) {
                            Task { await reader.load(ownerUID: uid) }
                        }
                    }
                    if reader.loading {
                        SkydownStatePanel(title: AppLocalized.text("feedback.state.loading", fallback: "Loading"),
                            message: copy("loading", "Loading review records…"), colorScheme: colorScheme, isLoading: true)
                    }
                    if reader.failed {
                        SkydownStatePanel(title: AppLocalized.text("feedback.state.error", fallback: "Error"),
                            message: copy("error", "Review records could not be loaded. Check access and connection; this does not mean there are no cases."),
                            colorScheme: colorScheme, tone: .error)
                    }
                    Group {
                        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
                        let entries = reader.entries.filter { $0.record.matches(query: query, environment: modeFilter, projectOutbox: false) }
                        Text(String(format: AppLocalized.text("owner.review.match_count", fallback: "%d matches · %d loaded"), entries.count, reader.entries.count))
                            .font(.inter(.caption)).foregroundStyle(.secondary)
                        Text(AppLocalized.text("owner.review.search.scope", fallback: "Search covers loaded records only."))
                            .font(AppTypography.bodyCaption).foregroundStyle(.secondary)
                        if entries.isEmpty && !reader.loading && !reader.failed {
                            Text(query.isEmpty && modeFilter == "all" ? copy("empty", "No records in this query.") : copy("no_match", "No matches among the loaded records."))
                                .foregroundStyle(.secondary)
                        }
                        ForEach(window.visibleRange(entries.count).map { entries[$0] }) { entry in
                            OwnerReviewRecordCard(record: entry.record, projectOutbox: false, date: entry.receivedAt,
                                expanded: Binding(get: { window.expanded.contains(entry.id) }, set: { value in
                                    if value != window.expanded.contains(entry.id) { window.toggle(entry.id) }
                                }))
                                .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                                .listRowBackground(Color.clear).listRowSeparator(.hidden)
                        }
                        if window.pageCount(entries.count) > 1 {
                            SkydownPageControls(page: Binding(get: { window.currentPage(entries.count) },
                                set: { window.move($0, total: entries.count) }), pageCount: window.pageCount(entries.count))
                        }
                    }
                    if reader.hasMore && !reader.loading {
                        Button(copy("more", "Load older records")) { Task { await reader.load(ownerUID: uid, more: true) } }
                            .frame(minHeight: SkydownActionTokens.minimumTarget)
                    }
                }
                .searchable(text: $search, prompt: copy("search", "Search loaded references"))
                .onChange(of: search) { _, _ in window.move(0, total: entriesCount) }
                .onChange(of: modeFilter) { _, _ in window.move(0, total: entriesCount) }
                .onChange(of: reader.loading) { _, loading in
                    if !loading { window.reconcile(loadedIDs: reader.entries.map(\.id), filteredCount: entriesCount) }
                }
                .onChange(of: reader.entries.map(\.id)) { _, ids in
                    if !reader.loading { window.reconcile(loadedIDs: ids, filteredCount: entriesCount) }
                }
            } else {
                Text(copy("owner_only", "Only the owner can view these records."))
            }
        }
        .navigationTitle(copy("title", "Payment review"))
        .scrollContentBackground(.hidden)
        .background(SkydownScreenBackground(colorScheme: colorScheme, world: .administration))
        .navigationBarTitleDisplayMode(.inline)
        .skydownNavigationChrome(colorScheme: colorScheme)
        .task(id: ownerUID) {
            reader.reset()
            search = ""
            modeFilter = "all"
            window = OwnerReviewWindow()
            if let uid = ownerUID { await reader.load(ownerUID: uid) }
        }
        .onDisappear { reader.reset() }
    }

    private var entriesCount: Int { reader.entries.filter { $0.record.matches(query: search, environment: modeFilter, projectOutbox: false) }.count }
}
