import Foundation

/// Presentation eligibility only. Request IDs, permissions and execution remain feature/server-owned.
enum ChatDraftEligibility {
    static func support(title: String, details: String, busy: Bool) -> Bool {
        !busy && !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && title.utf16.count <= 120 &&
            !details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && details.utf16.count <= 2000
    }

    static func operationReason(_ note: String, busy: Bool) -> Bool {
        !busy && !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && note.utf16.count <= 300
    }
}
