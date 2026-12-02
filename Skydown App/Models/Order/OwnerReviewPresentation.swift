import Foundation

/// Loaded private records only. No reconciliation, financial decisions or remote search.
struct OwnerReviewRecord {
    let id: String
    let values: [String: String]
    let mode: Bool?
    static let billingFields = ["status", "providerEventId", "customerId", "subscriptionId", "objectId", "expectedUid", "resolvedUid", "requestId"]
    static let outboxFields = ["status", "requestId"]
    func text(_ key: String) -> String? {
        guard let value = values[key], !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return value
    }
    func matches(query: String, environment: String, projectOutbox: Bool) -> Bool {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(with: Locale(identifier: "en_US_POSIX"))
        let fields = projectOutbox ? Self.outboxFields : Self.billingFields + ["eventType", "reason"]
        let candidates = [id] + fields.compactMap(text)
        let searchMatch = term.isEmpty || candidates.contains { $0.lowercased(with: Locale(identifier: "en_US_POSIX")).contains(term) }
        let environmentMatch = projectOutbox || environment == "all" || environment == "live" && mode == true
            || environment == "test" && mode == false || environment == "unknown" && mode == nil
        return searchMatch && environmentMatch
    }
    var reasonToken: String {
        switch values["reason"] {
        case "account_missing": return "missing"
        case "account_lifecycle_blocked": return "blocked"
        case "account_mapping_conflict": return "conflict"
        default: return "unknown"
        }
    }
    var outboxToken: String {
        switch values["status"] {
        case "queued", "retry_wait": return "queued"
        case "smtp_missing": return "smtp_missing"
        case "sending": return "sending"
        case "sent": return "sent"
        case "delivery_unknown": return "unknown"
        case "request_missing": return "missing"
        default: return "other"
        }
    }
}

/// In-memory viewport/disclosure only. Native account scopes own creation and destruction.
struct OwnerReviewWindow {
    static let pageSize = 6
    private(set) var page = 0
    private(set) var expanded: Set<String> = []
    func pageCount(_ total: Int) -> Int { total > 0 ? (total - 1) / Self.pageSize + 1 : 1 }
    func currentPage(_ total: Int) -> Int { min(max(0, page), pageCount(total) - 1) }
    func visibleRange(_ total: Int) -> Range<Int> {
        let count = max(0, total), start = currentPage(total) * Self.pageSize
        return start..<(start + min(Self.pageSize, count - start))
    }
    mutating func move(_ value: Int, total: Int) { page = min(max(0, value), pageCount(total) - 1) }
    mutating func toggle(_ id: String) {
        guard !id.isEmpty else { return }
        if expanded.contains(id) { expanded.remove(id) }
        else { expanded.insert(id) }
    }
    mutating func reconcile(loadedIDs: [String], filteredCount: Int) {
        expanded.formIntersection(Set(loadedIDs)); move(page, total: filteredCount)
    }
}
