import Foundation
import Combine

@MainActor
final class ProductionPackageInquiryStore: ObservableObject {
    @Published private(set) var receipt: AppRequestReceipt?
    @Published private(set) var sending = false
    @Published private(set) var error: String?
    private let service = FirebaseAppRequestSubmissionService()
    private let session = ProductionPackageSession()
    private var requestID = UUID()
    private var lastFields: [String: String]?
    var hasAttempt: Bool { lastFields != nil && receipt == nil }
    private var accountUID: String?
    private var generation = UUID()
    private var observation = UUID()

    /// Re-attaching (e.g. after a tab switch) keeps draft, request ID and receipt for the same account;
    /// a different account clears everything and tells the view to drop its draft.
    func observeAccounts(_ onChange: @escaping @MainActor () -> Void) {
        let token = UUID()
        observation = token
        let current = session.current?.uid
        if current != accountUID {
            reset(account: current)
            onChange()
        }
        session.observe { [weak self] uid in
            guard let self, self.observation == token, self.accountUID != uid else { return }
            self.reset(account: uid)
            onChange()
        }
    }

    /// Stops listening only. The view's lifetime owns the draft; leaving the screen (pop) discards both.
    func stopObserving() {
        observation = UUID()
        session.stop()
    }

    func resetDraft() { reset(account: accountUID) }

    private func reset(account: String?) {
        generation = UUID()
        accountUID = account
        requestID = UUID()
        lastFields = nil
        receipt = nil
        sending = false
        error = nil
    }

    func submit(package: String, version: String, fields: [String: String]) async {
        guard !sending, receipt == nil else { return }
        guard let user = session.current, user.uid == accountUID, user.verified else {
            error = "Bitte melde dich mit einer bestätigten Konto-E-Mail an."
            return
        }
        if lastFields != fields { requestID = UUID(); lastFields = fields }
        let context = generation
        sending = true
        error = nil
        defer { if context == generation { sending = false } }
        do {
            let result = try await service.submitProductionPackage(id: package, version: version,
                                                                  requestID: requestID, fields: fields)
            guard context == generation, session.current?.uid == user.uid else { return }
            receipt = result
        } catch {
            guard context == generation, session.current?.uid == user.uid else { return }
            self.error = "Anfrage konnte nicht bestätigt werden. Du kannst dieselben Angaben erneut senden."
        }
    }
}
