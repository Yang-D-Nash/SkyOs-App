import Combine
import Foundation

// Memory-only service seam for the real submission store. Firebase is not linked or initialized.
struct AppRequestReceipt { let requestID: String; let notificationStatus: String }
@MainActor protocol AppRequestSubmissionServicing {
    func submitProductionConsultation(_ request: ProductionConsultationRequest) async throws -> AppRequestReceipt
}
@MainActor final class MemoryProductionRequests: AppRequestSubmissionServicing {
    var pending: [CheckedContinuation<AppRequestReceipt, Error>] = []
    func submitProductionConsultation(_ request: ProductionConsultationRequest) async throws -> AppRequestReceipt {
        try await withCheckedThrowingContinuation { pending.append($0) }
    }
    func succeed(_ index: Int, _ id: String) { pending[index].resume(returning: AppRequestReceipt(requestID: id, notificationStatus: "test")) }
    func fail(_ index: Int) { pending[index].resume(throwing: NSError(domain: "memory-test", code: 1)) }
}

@main enum ProductionLeadSubmissionChecks {
    @MainActor static func main() async {
        var assertions = 0
        func expect(_ condition: @autoclosure () -> Bool, _ message: String) {
            precondition(condition(), message)
            assertions += 1
        }
        func settle() async { for _ in 0..<20 { await Task.yield() } }
        func draft(_ name: String) -> ProductionLeadContactDraft {
            var value = ProductionLeadContactDraft()
            value.name = name; value.email = "person@example.test"; value.acceptsContact = true
            return value
        }
        let calculator = ProductionCalculatorViewModel(initialProjectType: .imageFilm)
        let quote = calculator.leadDraft!
        let service = MemoryProductionRequests()
        var context: UInt64 = 0
        let store = ProductionLeadSubmissionStore(service: service, currentContext: { context }, observesContext: false)
        store.contactDraft = draft("A")
        let request = ProductionConsultationRequest(quote: quote, contact: store.contactDraft)
        store.submit(request); store.submit(request)
        await settle()
        expect(service.pending.count == 1, "double tap must not submit twice")
        service.fail(0); await settle()
        expect(!store.isSubmitting && store.submissionError != nil, "failure ends only the current attempt")
        expect(store.contactDraft == request.contact, "failed contact draft must remain")
        store.submit(request); await settle()
        service.succeed(1, "retry-receipt"); await settle()
        expect(store.receiptMessage?.contains("retry-receipt") == true, "explicit retry can complete")
        expect(store.contactDraft == ProductionLeadContactDraft(), "unchanged successful draft can clear")

        store.contactDraft = draft("A again")
        let oldRequest = ProductionConsultationRequest(quote: quote, contact: store.contactDraft)
        store.submit(oldRequest); await settle()
        context = 1; store.synchronizeContext(); context = 2; store.synchronizeContext()
        expect(store.contactDraft == ProductionLeadContactDraft(), "account change clears private data")
        service.succeed(2, "stale-A"); await settle()
        expect(store.receiptMessage == nil && !store.isSubmitting, "A to B to A rejects stale receipts")

        store.contactDraft = draft("new draft")
        store.submit(ProductionConsultationRequest(quote: quote, contact: store.contactDraft)); await settle()
        store.cancelPending()
        store.contactDraft = draft("replacement")
        let replacement = ProductionConsultationRequest(quote: quote, contact: store.contactDraft)
        store.submit(replacement); await settle()
        service.succeed(3, "cancelled"); await settle()
        expect(store.isSubmitting && store.receiptMessage == nil, "cancelled success cannot finish a new attempt")
        service.fail(4); await settle()
        expect(!store.isSubmitting && store.contactDraft == replacement.contact, "new failure preserves the new draft")

        store.submit(replacement); await settle()
        store.contactDraft.name = "edited while awaiting"
        service.succeed(5, "receipt-with-newer-draft"); await settle()
        expect(store.contactDraft.name == "edited while awaiting", "late success cannot erase a newer draft")

        let privateProject = ProductionCalculatorCatalog.projectTypes.first { $0.segment == .privateClient }!
        calculator.selectProjectType(privateProject)
        expect(calculator.selectedProjectType == .imageFilm, "stale project callback cannot mix pricing segments")
        calculator.retreat()
        expect(calculator.selectedProjectType == .imageFilm, "back navigation preserves the quote choice")
        print("Production lead submission: \(assertions) memory assertions passed. No server, booking, model or device test.")
    }
}
