import SwiftUI
import FirebaseAuth
import FirebaseFirestore

private struct SubscriptionReviewEntry: Identifiable {
    let id: String
    let data: [String: Any]
    func text(_ key: String) -> String { data[key] as? String ?? "—" }
    var receivedAt: Date? { (data["receivedAt"] as? Timestamp)?.dateValue() }
    var mode: Bool? { data["livemode"] as? Bool }
    func matches(_ query: String) -> Bool {
        query.isEmpty || ([id] + ["providerEventId", "objectId", "customerId", "subscriptionId", "expectedUid", "resolvedUid", "requestId", "status"]
            .map { text($0) }).contains { $0.localizedStandardContains(query) }
    }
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
                    let entries = reader.entries.filter { $0.matches(search.trimmingCharacters(in: .whitespacesAndNewlines)) }
                    Text(String(format: AppLocalized.text("billing.review.count", fallback: "%d shown · %d loaded"), entries.count, reader.entries.count))
                        .font(.caption).foregroundStyle(.secondary)
                    if entries.isEmpty && !reader.loading && !reader.failed {
                        Text(copy("empty", "No matches among the loaded notification jobs."))
                    }
                    ForEach(entries) { entry in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(statusTitle(entry.text("status"))).font(AppTypography.sectionHeadline)
                            Text(entry.text("status")).font(.caption.monospaced()).foregroundStyle(.secondary)
                            Text(copy("reference", "Request reference")).font(.caption)
                            Text(entry.text("requestId")).font(.caption.monospaced()).textSelection(.enabled)
                            if let attempts = entry.data["attempts"] as? NSNumber {
                                Text(String(format: copy("attempts", "%d transport attempts"), attempts.intValue)).font(.caption)
                            }
                            if let date = (entry.data["createdAt"] as? Timestamp)?.dateValue() {
                                Text(date, format: .dateTime).font(.caption)
                            }
                            if let date = (entry.data["dueAt"] as? Timestamp)?.dateValue() {
                                Text(copy("check_after", "Next processing check / lease deadline")).font(.caption)
                                Text(date, format: .dateTime).font(.caption)
                            }
                        }
                        .padding(.vertical, 6)
                        .accessibilityIdentifier("project.outbox.entry.\(entry.id)")
                    }
                    if reader.hasMore && !reader.loading {
                        Button(AppLocalized.text("billing.review.more", fallback: "Load older records")) {
                            Task { await reader.load(ownerUID: uid, more: true) }
                        }.frame(minHeight: 44)
                    }
                }
                .searchable(text: $search, prompt: AppLocalized.text("billing.review.search", fallback: "Search loaded references"))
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
            if let uid = ownerUID { await reader.load(ownerUID: uid) }
        }
        .onDisappear { reader.reset() }
    }

    private func statusTitle(_ value: String) -> String {
        switch value {
        case "queued", "retry_wait": return copy("queued", "Waiting for processing")
        case "smtp_missing": return copy("smtp_missing", "Mail configuration missing or invalid")
        case "sending": return copy("sending", "Transport attempt claimed")
        case "sent": return copy("sent", "Accepted by mail transport")
        case "delivery_unknown": return copy("unknown", "Delivery uncertain — review required")
        case "request_missing": return copy("missing", "Request missing — review required")
        default: return copy("other", "Unknown state — review required")
        }
    }
}

/// Read-only, owner-gated inspection; no financial changes or provider links/actions.
@MainActor
struct SubscriptionReviewAdminView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var authManager: AuthManager
    @StateObject private var reader = SubscriptionReviewReader()
    @State private var search = ""
    @State private var modeFilter = "all"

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
                        let entries = reader.entries.filter {
                            $0.matches(query) && (modeFilter == "all" ||
                                (modeFilter == "live" && $0.mode == true) ||
                                (modeFilter == "test" && $0.mode == false) ||
                                (modeFilter == "unknown" && $0.mode == nil))
                        }
                        Text(String(format: copy("count", "%d shown · %d loaded"), entries.count, reader.entries.count))
                            .font(.caption).foregroundStyle(.secondary)
                        if entries.isEmpty && !reader.loading && !reader.failed {
                            Text(query.isEmpty && modeFilter == "all" ? copy("empty", "No records in this query.") : copy("no_match", "No matches among the loaded records."))
                                .foregroundStyle(.secondary)
                        }
                        ForEach(entries) { entry in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(entry.text("eventType")).font(AppTypography.sectionHeadline)
                                Text(reason(entry.text("reason"))).font(AppTypography.bodyCaption)
                                Text(entry.mode == true ? "LIVE" : entry.mode == false ? "TEST" : "—")
                                    .font(.caption.weight(.semibold))
                                if let date = entry.receivedAt { Text(date, format: .dateTime).font(.caption) }
                                ForEach(["status", "providerEventId", "customerId", "subscriptionId", "objectId", "expectedUid", "resolvedUid"], id: \.self) { key in
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(fieldTitle(key)).font(.caption).foregroundStyle(.secondary)
                                        Text(entry.text(key)).font(.caption.monospaced()).textSelection(.enabled)
                                    }
                                }
                            }
                            .padding(.vertical, 6)
                            .accessibilityIdentifier("billing.review.entry.\(entry.id)")
                        }
                    }
                    if reader.hasMore && !reader.loading {
                        Button(copy("more", "Load older records")) { Task { await reader.load(ownerUID: uid, more: true) } }
                            .frame(minHeight: 44)
                    }
                }
                .searchable(text: $search, prompt: copy("search", "Search loaded references"))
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
            if let uid = ownerUID { await reader.load(ownerUID: uid) }
        }
        .onDisappear { reader.reset() }
    }

    private func reason(_ code: String) -> String {
        switch code {
        case "account_missing": return copy("reason.missing", "Account could not be found.")
        case "account_lifecycle_blocked": return copy("reason.blocked", "Account is blocked for deletion or review.")
        case "account_mapping_conflict": return copy("reason.conflict", "Provider references and account assignment conflict.")
        default: return copy("reason.unknown", "Unknown review reason; inspect the original provider event.")
        }
    }

    private func fieldTitle(_ key: String) -> String {
        let fallback: String
        switch key {
        case "status": fallback = "Review status"
        case "providerEventId": fallback = "Stripe event"
        case "customerId": fallback = "Stripe customer"
        case "subscriptionId": fallback = "Stripe subscription"
        case "objectId": fallback = "Provider object"
        case "expectedUid": fallback = "Account in event metadata"
        case "resolvedUid": fallback = "Matched account"
        default: fallback = key
        }
        return copy("field.\(key)", fallback)
    }
}
