import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor final class FirebaseStoreProductConfigurationService: StoreProductConfigurationServing {
    private let firestore: Firestore
    private let isCurrent: () -> Bool
    private var originals: [String: [String: Any]] = [:]
    private var absentTokens = Set<String>()
    init(firestore: Firestore = .firestore(), isCurrent: @escaping () -> Bool) { self.firestore = firestore; self.isCurrent = isCurrent }
    private func requireCurrent() throws {
        guard isCurrent() else { throw failure("Owner-Sitzung geändert. Verwaltung neu öffnen.") }
    }
    private func failure(_ message: String) -> NSError { NSError(domain: "StoreProductConfiguration", code: 409, userInfo: [NSLocalizedDescriptionKey: message]) }
    func load() async throws -> StoreProductConfigurationSnapshot {
        try requireCurrent()
        let snapshot = try await firestore.collection("appConfig").document("paymentMethods").getDocument(source: .server)
        try requireCurrent()
        guard !snapshot.metadata.isFromCache, !snapshot.metadata.hasPendingWrites else { throw failure("Bestätigte Serverdaten fehlen.") }
        let raw = snapshot.data()?["aiSubscriptions"]
        guard raw == nil || raw is [String: Any] else { throw failure("Unbekanntes Abo-Konfigurationsformat. Nicht überschreiben.") }
        let data = raw as? [String: Any] ?? [:]
        let decoded = try StoreProductConfiguration.decode(data)
        let token = UUID().uuidString
        originals = [token: data]; absentTokens = raw == nil ? [token] : []
        return .init(draft: decoded, token: token)
    }
    func save(_ draft: StoreProductConfiguration, expectedToken: String) async throws {
        try requireCurrent()
        guard let expected = originals[expectedToken], draft.issue == nil else { throw failure(draft.issue ?? "Serverstand zuerst laden.") }
        let reference = firestore.collection("appConfig").document("paymentMethods")
        let absent = absentTokens.contains(expectedToken)
        let normalized = draft.normalized
        _ = try await firestore.runTransaction { transaction, errorPointer in
            do {
                let snapshot = try transaction.getDocument(reference)
                let raw = snapshot.data()?["aiSubscriptions"]
                guard raw == nil || raw is [String: Any] else {
                    throw NSError(domain: "StoreProductConfiguration", code: 409, userInfo: [NSLocalizedDescriptionKey: "Abo-Konfiguration inzwischen geändert. Entwurf prüfen und Serverstand neu laden."])
                }
                let updated = try StoreProductConfigurationMutation.prepare(current: raw as? [String: Any], expected: absent ? nil : expected, draft: normalized)
                transaction.setData(["aiSubscriptions": updated, "updatedAt": FieldValue.serverTimestamp()], forDocument: reference, merge: true)
                return nil
            } catch { errorPointer?.pointee = error as NSError; return nil }
        }
        try requireCurrent()
        originals = [:]; absentTokens = []
    }
    static func makeStore(isOwner: @escaping () -> Bool) -> StoreProductConfigurationStore {
        let uid = Auth.auth().currentUser?.uid; let revision = OwnerSessionContext.revision
        let current = { uid != nil && Auth.auth().currentUser?.uid == uid && OwnerSessionContext.revision == revision && isOwner() }
        return StoreProductConfigurationStore(service: FirebaseStoreProductConfigurationService(isCurrent: current), isCurrent: current)
    }
}
