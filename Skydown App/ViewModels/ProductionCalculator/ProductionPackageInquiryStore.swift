import Foundation
import Combine
import FirebaseAuth

@MainActor
final class ProductionPackageInquiryStore: ObservableObject {
    @Published private(set) var receipt: AppRequestReceipt?
    @Published private(set) var sending = false
    @Published private(set) var error: String?
    private let service = FirebaseAppRequestSubmissionService()
    private var requestID = UUID()
    private var lastFields: [String: String]?
    private var accountUID: String?
    private var generation = UUID()

    func reset(account: String?) {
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
        guard let user = Auth.auth().currentUser, user.uid == accountUID, user.isEmailVerified else {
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
            guard context == generation, Auth.auth().currentUser?.uid == user.uid else { return }
            receipt = result
        } catch {
            guard context == generation, Auth.auth().currentUser?.uid == user.uid else { return }
            self.error = "Anfrage konnte nicht bestätigt werden. Du kannst dieselben Angaben erneut senden."
        }
    }
}
