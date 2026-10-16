import Foundation
import FirebaseFirestore

extension FirebaseMerchCatalogWriter {
    /// One atomic transaction. Retries never overwrite edits or publish products.
    func importReviewedCollectionDrafts(imagesByID: [String: [String]], legacyProducts: [MerchandiseItem]) async throws -> MerchCollectionSeed.ImportResult {
        let collections = MerchCollectionSeed.collections
        let pieces = MerchCollectionSeed.pieces
        let sizeGuides = try MerchSizeGuideCatalog.load()
        guard legacyProducts.count <= 200,
              legacyProducts.allSatisfy({ $0.isLegacyShopifyImport && $0.id?.isEmpty == false }),
              Set(legacyProducts.compactMap(\.id)).count == legacyProducts.count else {
            throw NSError(domain: "MerchImport", code: 400, userInfo: [NSLocalizedDescriptionKey: "Die Auswahl alter Testimporte ist ungültig oder zu groß. Nichts wurde geändert."])
        }
        let result = try await firestore.runTransaction { transaction, errorPointer in
            do {
                var missingCollections: [MerchCollectionSeed.Collection] = []
                var missingPieces: [MerchCollectionSeed.Piece] = []
                for product in legacyProducts {
                    let ref = self.firestore.collection("merchandise").document(product.id!)
                    let snapshot = try transaction.getDocument(ref)
                    try MerchCatalogVersion.requireUnchanged(snapshot.data(), expected: product.adminVersion)
                }
                for collection in collections {
                    let ref = self.firestore.collection("merchCategories").document("catalog-\(collection.id)")
                    let snapshot = try transaction.getDocument(ref)
                    if !snapshot.exists {
                        missingCollections.append(collection)
                    } else if snapshot.data()?["slug"] as? String != collection.id {
                        throw NSError(domain: "MerchImport", code: 409, userInfo: [
                            NSLocalizedDescriptionKey: "Eine Kollektions-ID ist bereits anders belegt. Nichts wurde geändert."
                        ])
                    }
                }
                // All reads precede all writes, including private-cost collision checks.
                for piece in pieces {
                    let ref = self.firestore.collection("merchandise").document(piece.id)
                    let snapshot = try transaction.getDocument(ref)
                    if snapshot.exists {
                        guard snapshot.data()?["sku"] as? String == piece.sku else {
                            throw NSError(domain: "MerchImport", code: 409, userInfo: [
                                NSLocalizedDescriptionKey: "Eine Import-ID ist bereits anders belegt. Nichts wurde geändert."
                            ])
                        }
                    } else {
                        let costs = try transaction.getDocument(self.firestore.collection("merchandiseCosts").document(piece.id))
                        guard !costs.exists else {
                            throw NSError(domain: "MerchImport", code: 409, userInfo: [
                                NSLocalizedDescriptionKey: "Zu einer Import-ID existieren bereits private Kosten. Bitte Bestand prüfen."
                            ])
                        }
                        missingPieces.append(piece)
                    }
                }
                for collection in missingCollections {
                    let ref = self.firestore.collection("merchCategories").document("catalog-\(collection.id)")
                    transaction.setData([
                        "name": collection.title, "slug": collection.id,
                        "subtitle": "", "imageURL": "", "isVisibleInApp": false,
                        "sortOrder": (collections.firstIndex(where: { $0.id == collection.id })! + 1) * 10,
                        "updatedAt": FieldValue.serverTimestamp()
                    ], forDocument: ref)
                }
                for piece in missingPieces {
                    guard let guide = sizeGuides[piece.id] else {
                        throw NSError(domain: "MerchImport", code: 400, userInfo: [NSLocalizedDescriptionKey: "Modellbezogene Größentabelle fehlt."])
                    }
                    guard let images = imagesByID[piece.id], images.count == 2,
                          images.allSatisfy({ URL(string: $0)?.scheme == "https" }) else {
                        throw NSError(domain: "MerchImport", code: 409, userInfo: [NSLocalizedDescriptionKey: "Produktbilder fehlen. Es wurden keine Entwürfe gespeichert."])
                    }
                    let ref = self.firestore.collection("merchandise").document(piece.id)
                    let variants = piece.draftVariants(sizeGuide: guide).map { variant -> [String: Any] in
                        ["id": variant.id, "title": variant.title, "size": variant.size ?? "",
                         "color": variant.color ?? "", "sku": variant.sku ?? "",
                         "price": 0, "currency": "EUR", "availableForSale": false]
                    }
                    transaction.setData([
                        "name": piece.title, "description": piece.description,
                        "price": 0, "currency": "EUR", "sku": piece.sku,
                        "imageURLs": images, "imageUrls": images, "variants": variants,
                        "sizeGuide": try Firestore.Encoder().encode(guide),
                        "available": false, "availableForSale": false,
                        "isVisibleInApp": false, "isArchived": false, "featured": false,
                        "shopifySyncActive": false, "source": "manual",
                        "fulfillmentProvider": "manual", "trackInventory": false,
                        "categoryId": "catalog-\(piece.collectionID)",
                        "category": collections.first(where: { $0.id == piece.collectionID })!.title,
                        "sortOrder": (pieces.firstIndex(where: { $0.id == piece.id })! + 1) * 10,
                        "createdAt": FieldValue.serverTimestamp(), "updatedAt": FieldValue.serverTimestamp()
                    ], forDocument: ref)
                }
                for product in legacyProducts {
                    let ref = self.firestore.collection("merchandise").document(product.id!)
                    transaction.updateData([
                        "isArchived": true, "isVisibleInApp": false,
                        "available": false, "availableForSale": false, "shopifySyncActive": false,
                        "updatedAt": FieldValue.serverTimestamp()
                    ], forDocument: ref)
                }
                return ["created": missingPieces.count, "archived": legacyProducts.count] as NSDictionary
            } catch {
                errorPointer?.pointee = error as NSError
                return nil
            }
        }
        guard let counts = result as? [String: NSNumber], let created = counts["created"], let archived = counts["archived"] else {
            throw NSError(domain: "MerchImport", code: 500, userInfo: [NSLocalizedDescriptionKey: "Importergebnis konnte nicht bestätigt werden. Bitte Serverdaten neu laden."])
        }
        return .init(createdCount: created.intValue, archivedCount: archived.intValue)
    }
}
