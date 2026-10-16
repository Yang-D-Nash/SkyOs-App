import Foundation
import FirebaseFirestore

@MainActor
protocol MerchCatalogWriting {
    func importReviewedCollectionDrafts(imagesByID: [String: [String]], legacyProducts: [MerchandiseItem]) async throws -> MerchCollectionSeed.ImportResult
    func reorder(collection: String, orderedIDs: [String], expectedPositions: [String: Int]) async throws
    func save(category: MerchandiseCategory) async throws
    func deleteCategory(category: MerchandiseCategory) async throws
    func save(product: MerchandiseItem, original: MerchandiseItem) async throws
    func archive(product: MerchandiseItem, restore: Bool) async throws
}

@MainActor
final class FirebaseMerchCatalogWriter: MerchCatalogWriting {
    let firestore: Firestore

    init(firestore: Firestore = .firestore()) {
        self.firestore = firestore
    }

    func reorder(collection: String, orderedIDs: [String], expectedPositions: [String: Int]) async throws {
        let references = orderedIDs.map { firestore.collection(collection).document($0) }
        _ = try await firestore.runTransaction { transaction, errorPointer in
            do {
                // All reads precede writes. A changed position aborts rather than overwriting another edit.
                for reference in references {
                    let snapshot = try transaction.getDocument(reference)
                    guard let data = snapshot.data(),
                          ((data["sortOrder"] as? NSNumber)?.intValue ?? 0) == expectedPositions[reference.documentID] else {
                        throw NSError(domain: "MerchCatalog", code: 409, userInfo: [NSLocalizedDescriptionKey: "Die Reihenfolge wurde inzwischen geändert oder ein Eintrag entfernt. Bitte die Liste aktualisieren und erneut sortieren."])
                    }
                }
                for (index, reference) in references.enumerated() {
                    transaction.updateData(["sortOrder": (index + 1) * 10, "updatedAt": FieldValue.serverTimestamp()], forDocument: reference)
                }
                return nil
            } catch {
                errorPointer?.pointee = error as NSError
                return nil
            }
        }
    }

    func save(category: MerchandiseCategory) async throws {
        let id = category.id.trimmingCharacters(in: .whitespacesAndNewlines)
        let reference = id.isEmpty
            ? firestore.collection("merchCategories").document()
            : firestore.collection("merchCategories").document(id)
        let payload: [String: Any] = [
            "name": category.name.trimmedAdmin,
            "slug": category.slug.trimmedAdmin.isEmpty ? category.name.adminSlug : category.slug.adminSlug,
            "subtitle": category.subtitle.trimmedAdmin,
            "imageURL": category.imageURL.trimmedAdmin,
            "isVisibleInApp": category.isVisibleInApp,
            "sortOrder": category.sortOrder,
            "updatedAt": FieldValue.serverTimestamp(),
        ]
        _ = try await firestore.runTransaction { transaction, errorPointer in
            do {
                let snapshot = try transaction.getDocument(reference)
                if category.adminVersion != nil {
                    try MerchCatalogVersion.requireUnchanged(snapshot.data(), expected: category.adminVersion)
                } else if snapshot.exists {
                    throw NSError(domain: "MerchCatalog", code: 409, userInfo: [NSLocalizedDescriptionKey: "Die Kategorie existiert bereits oder wurde verändert. Bitte neu öffnen."])
                }
                transaction.setData(payload, forDocument: reference, merge: true)
                return nil
            } catch { errorPointer?.pointee = error as NSError; return nil }
        }
    }

    func deleteCategory(category: MerchandiseCategory) async throws {
        let reference = firestore.collection("merchCategories").document(category.id)
        _ = try await firestore.runTransaction { transaction, errorPointer in
            do {
                let snapshot = try transaction.getDocument(reference)
                try MerchCatalogVersion.requireUnchanged(snapshot.data(), expected: category.adminVersion)
                transaction.deleteDocument(reference)
                return nil
            } catch { errorPointer?.pointee = error as NSError; return nil }
        }
    }

    func archive(product: MerchandiseItem, restore: Bool = false) async throws {
        guard let id = product.id, !id.isEmpty else { return }
        let reference = firestore.collection("merchandise").document(id)
        _ = try await firestore.runTransaction { transaction, errorPointer in
            do {
                let snapshot = try transaction.getDocument(reference)
                try MerchCatalogVersion.requireUnchanged(snapshot.data(), expected: product.adminVersion)
                transaction.updateData([
                    "isArchived": !restore, "isVisibleInApp": false, "availableForSale": false,
                    "updatedAt": FieldValue.serverTimestamp(),
                ], forDocument: reference)
                return nil
            } catch { errorPointer?.pointee = error as NSError; return nil }
        }
    }
}
