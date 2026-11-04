import Combine
import Foundation

/// Owns the contact draft and receipt lifetime. A local receipt is not a booked production.
@MainActor final class ProductionLeadSubmissionStore: ObservableObject {
    @Published var contactDraft = ProductionLeadContactDraft()
    @Published private(set) var isSubmitting = false
    @Published private(set) var submissionError: String?
    @Published private(set) var receiptMessage: String?
    @Published private(set) var contextRevision: UInt64
    private let service: AppRequestSubmissionServicing
    private let currentContext: @MainActor () -> UInt64
    private var revision: UInt64 = 0
    private var task: Task<Void, Never>?
    private var contextObserver: NSObjectProtocol?

    init(service: AppRequestSubmissionServicing, currentContext: @escaping @MainActor () -> UInt64 = { OwnerSessionContext.revision },
         observesContext: Bool = true) {
        self.service = service
        self.currentContext = currentContext
        contextRevision = currentContext()
        if observesContext {
            contextObserver = OwnerSessionContext.observe { [weak self] in self?.synchronizeContext() }
        }
    }

    deinit {
        task?.cancel()
        if let contextObserver { NotificationCenter.default.removeObserver(contextObserver) }
    }

    func synchronizeContext() {
        guard contextRevision != currentContext() else { return }
        cancelPending()
        contextRevision = currentContext()
        contactDraft = ProductionLeadContactDraft()
        receiptMessage = nil
        submissionError = nil
    }

    func prepareCapture() {
        synchronizeContext()
        submissionError = nil
        receiptMessage = nil
    }

    func submit(_ request: ProductionConsultationRequest) {
        synchronizeContext()
        guard !isSubmitting, request.contact.canSubmit else { return }
        revision &+= 1
        let attempt = revision
        let context = contextRevision
        isSubmitting = true
        submissionError = nil
        receiptMessage = nil
        task = Task { [weak self, service] in
            do {
                let receipt = try await service.submitProductionConsultation(request)
                guard let self, self.accepts(attempt, context: context) else { return }
                self.isSubmitting = false
                if self.contactDraft == request.contact { self.contactDraft = ProductionLeadContactDraft() }
                self.receiptMessage = "Danke, \(request.contact.trimmedName). Deine Anfrage ist eingegangen. Referenz: \(receipt.requestID)."
            } catch {
                guard let self, self.accepts(attempt, context: context) else { return }
                self.isSubmitting = false
                self.submissionError = error.localizedDescription
            }
        }
    }

    /// Cancellation suppresses stale local responses, not a request already received by the server.
    func cancelPending() {
        revision &+= 1
        task?.cancel()
        task = nil
        isSubmitting = false
    }

    private func accepts(_ attempt: UInt64, context: UInt64) -> Bool {
        !Task.isCancelled && attempt == revision && context == contextRevision && context == currentContext()
    }
}
