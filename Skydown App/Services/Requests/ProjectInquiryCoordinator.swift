import Foundation

enum ProjectInquiryCoordinatorError: Error {
    case disabled
    case busy
    case accountChanged
}

struct ProjectInquirySubmissionOutcome {
    let receipt: ProjectInquiryReceipt
    /// False: keep the receipt visible; the journal still contains the frozen request.
    let receiptStoredLocally: Bool
}

/// Explicitly injected orchestration. Nothing constructs this from the live UI yet.
@MainActor
final class ProjectInquiryCoordinator {
    private let store: ProjectInquiryDraftStore
    private let client: ProjectInquiryClient
    private let currentUID: () -> String?
    private let submissionEnabled: () -> Bool
    private var isSubmitting = false

    init(store: ProjectInquiryDraftStore, client: ProjectInquiryClient,
         currentUID: @escaping () -> String?, submissionEnabled: @escaping () -> Bool = { false }) {
        self.store = store
        self.client = client
        self.currentUID = currentUID
        self.submissionEnabled = submissionEnabled
    }

    func restore() throws -> StoredProjectInquiry? {
        guard !isSubmitting else { throw ProjectInquiryCoordinatorError.busy }
        return try store.load(ownerUID: currentUID())
    }

    func saveEditing(_ draft: ProjectInquiryDraft) throws {
        guard !isSubmitting else { throw ProjectInquiryCoordinatorError.busy }
        try store.saveEditing(draft, ownerUID: currentUID())
    }

    func clearResolvedOrEditing() throws {
        guard !isSubmitting else { throw ProjectInquiryCoordinatorError.busy }
        try store.clearResolvedOrEditing(ownerUID: currentUID())
    }

    /// User initiated only. No automatic background retries or new request IDs.
    func submitSaved() async throws -> ProjectInquirySubmissionOutcome {
        guard !isSubmitting else { throw ProjectInquiryCoordinatorError.busy }
        guard submissionEnabled() else { throw ProjectInquiryCoordinatorError.disabled }
        try Task.checkCancellation()
        isSubmitting = true
        defer { isSubmitting = false }
        let ownerUID = currentUID()
        if let receipt = try store.load(ownerUID: ownerUID)?.receipt {
            return ProjectInquirySubmissionOutcome(receipt: receipt, receiptStoredLocally: true)
        }
        let draft = try store.prepareSubmission(ownerUID: ownerUID)
        guard currentUID() == ownerUID else { throw ProjectInquiryCoordinatorError.accountChanged }
        guard submissionEnabled() else { throw ProjectInquiryCoordinatorError.disabled }
        let receipt = try await client.submit(draft)
        guard currentUID() == ownerUID else { throw ProjectInquiryCoordinatorError.accountChanged }
        do {
            try store.recordReceipt(receipt, for: draft.clientRequestID, ownerUID: ownerUID)
            return ProjectInquirySubmissionOutcome(receipt: receipt, receiptStoredLocally: true)
        } catch {
            // Server confirmation is real even when the local disk write fails.
            return ProjectInquirySubmissionOutcome(receipt: receipt, receiptStoredLocally: false)
        }
    }
}
