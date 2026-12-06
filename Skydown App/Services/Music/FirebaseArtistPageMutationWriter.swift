import Foundation
import FirebaseFirestore

@MainActor
final class FirebaseArtistPageMutationWriter {
    private let firestore: Firestore
    init(firestore: Firestore) { self.firestore = firestore }

    func save(_ page: ArtistPage, previous: ArtistPage? = nil) async throws {
        try Task.checkCancellation()
        let baseline = previous ?? page
        let version: ArtistPageMutationVersion
        if let loaded = baseline.mutationVersion { version = loaded }
        else {
            guard baseline.isPlaceholder else { throw ArtistPageMutationFailure.missingBaseline }
            version = .init(source: .init(id: baseline.id, exists: false, fingerprint: nil),
                            baselineName: baseline.artistName, related: [], storedName: nil, storedSlug: nil,
                            createdAtSeconds: nil, createdAtNanoseconds: nil)
        }
        let name = page.artistName.trimmingCharacters(in: .whitespacesAndNewlines)
        let plan = try ArtistPageCatalogSavePlan(version: version, desiredName: name,
            canonicalNewID: artistPageDocumentID(brand: page.brand, artistName: name))
        let destinationID = plan.destinationID
        guard !name.isEmpty, version.source.id.hasPrefix(page.brand.rawValue + "-"),
              !version.source.id.contains("/"), !destinationID.contains("/") else { throw ArtistPageMutationFailure.invalidIdentity }
        let mirror = ArtistPageMutationPayload.mirrorID(for: page).map { id in
            version.related.first(where: { $0.id == id }) ?? .init(id: id, exists: false, fingerprint: nil)
        }
        let request = ArtistPageMutationRequest(source: version.source, destinationID: destinationID, mirror: mirror, collisionID: plan.collisionID)
        let payload = ArtistPageMutationPayload.make(page, destinationID: destinationID, version: version, plan: plan)
        let mirrorPayload = ArtistPageMutationPayload.mirror(page)
        let collection = firestore.collection("artistPages")
        try await transaction { transaction, lease in
            let port = FirestoreArtistPageMutationPort(transaction: transaction,
                collection: collection, lease: lease,
                destinationID: destinationID, payload: payload, mirrorID: mirror?.id, mirrorPayload: mirrorPayload)
            try ArtistPageMutationDriver.save(request, port: port)
        }
    }

    func delete(_ page: ArtistPage) async throws {
        try Task.checkCancellation()
        guard let expected = page.mutationVersion?.source else { throw ArtistPageMutationFailure.missingBaseline }
        guard expected.id == page.id, !expected.id.contains("/") else { throw ArtistPageMutationFailure.invalidIdentity }
        let collection = firestore.collection("artistPages")
        try await transaction { transaction, lease in
            let port = FirestoreArtistPageMutationPort(transaction: transaction,
                collection: collection, lease: lease)
            try ArtistPageMutationDriver.delete(expected, port: port)
        }
    }

    private func transaction(_ operation: @escaping (Transaction, ArtistPageMutationLease) throws -> Void) async throws {
        let lease = ArtistPageMutationLease()
        let observer = OwnerSessionContext.observe { lease.invalidate() }
        defer { NotificationCenter.default.removeObserver(observer) }
        try await withTaskCancellationHandler {
            _ = try await firestore.runTransaction { transaction, errorPointer in
                do { try lease.check(); try operation(transaction, lease); try lease.check(); return nil }
                catch { errorPointer?.pointee = error as NSError; return nil }
            }
        } onCancel: { lease.invalidate() }
        try lease.check()
    }
}

private final class FirestoreArtistPageMutationPort: ArtistPageMutationPort {
    let transaction: Transaction
    let collection: CollectionReference
    let lease: ArtistPageMutationLease
    let destinationID: String?
    let payload: [String: Any]
    let mirrorID: String?
    let mirrorPayload: [String: Any]
    /// Fields read inside this transaction, so legacy fields can be removed on write.
    private var storedData: [String: [String: Any]] = [:]

    init(transaction: Transaction, collection: CollectionReference, lease: ArtistPageMutationLease,
         destinationID: String? = nil, payload: [String: Any] = [:], mirrorID: String? = nil, mirrorPayload: [String: Any] = [:]) {
        self.transaction = transaction; self.collection = collection; self.lease = lease
        self.destinationID = destinationID; self.payload = payload; self.mirrorID = mirrorID; self.mirrorPayload = mirrorPayload
    }

    func read(_ id: String) throws -> ArtistPageMutationDocument {
        try lease.check()
        let document = try transaction.getDocument(collection.document(id))
        try lease.check()
        storedData[id] = document.data()
        let desired = id == destinationID ? payload : (id == mirrorID ? mirrorPayload : [:])
        return .init(exists: document.exists, fingerprint: ArtistPageDocumentFingerprint.token(document.data()),
                     matchesDesired: !desired.isEmpty && ArtistPageDocumentFingerprint.matches(document.data(), desired: desired))
    }
    func writeDestination(_ id: String) throws {
        try lease.check(); transaction.setData(ArtistPageMutationPayload.removingLegacyFields(payload, existing: storedData[id]),
                                               forDocument: collection.document(id), merge: true)
    }
    func writeMirror(_ id: String) throws {
        try lease.check(); transaction.updateData(ArtistPageMutationPayload.removingLegacyFields(mirrorPayload, existing: storedData[id]),
                                                  forDocument: collection.document(id))
    }
    func remove(_ id: String) throws {
        try lease.check(); transaction.deleteDocument(collection.document(id))
    }
}
