import Foundation
import CryptoKit
import FirebaseAuth
import FirebaseStorage

@MainActor
protocol MerchCollectionImageImporting {
    func uploadPreviews(for pieces: [MerchCollectionSeed.Piece]) async throws -> [String: [String]]
}

/// Uploads only the reviewed local previews, never provider URLs or credentials.
@MainActor
final class FirebaseMerchCollectionImageImporter: MerchCollectionImageImporting {
    private struct Manifest: Decodable {
        let schemaVersion: Int
        let images: [Preview]
    }
    private struct Preview: Decodable {
        let pieceID: String
        let color: String
        let front: String
        let back: String
    }

    func uploadPreviews(for pieces: [MerchCollectionSeed.Piece]) async throws -> [String: [String]] {
        guard !pieces.isEmpty else { return [:] }
        guard let uid = Auth.auth().currentUser?.uid else { throw failure("Bitte zuerst anmelden.") }
        guard let file = Bundle.main.url(forResource: "merch-collection-mockups-20261016", withExtension: "json") else {
            throw failure("Die geprüften Produktvorschauen fehlen im App-Paket.")
        }
        let manifest = try JSONDecoder().decode(Manifest.self, from: Data(contentsOf: file))
        guard manifest.schemaVersion == 1, manifest.images.count <= 40,
              Set(manifest.images.map(\.pieceID)).count == manifest.images.count else {
            throw failure("Die Produktvorschauen sind ungültig. Es wurden keine Entwürfe angelegt.")
        }
        // Validate the entire requested set before making any storage writes.
        var assets: [(pieceID: String, side: String, data: Data)] = []
        for piece in pieces {
            guard let preview = manifest.images.first(where: { $0.pieceID == piece.id }) else {
                throw failure("Für \(piece.title) fehlen Produktvorschauen.")
            }
            for (side, encoded) in [("front", preview.front), ("back", preview.back)] {
                guard let data = Data(base64Encoded: encoded), data.count <= 250_000,
                      data.starts(with: [0xff, 0xd8, 0xff]) else {
                    throw failure("Eine Produktvorschau ist beschädigt oder zu groß.")
                }
                assets.append((piece.id, side, data))
            }
        }
        var urls: [String: [String]] = [:]
        for asset in assets {
            try requireSession(uid)
            let hash = SHA256.hash(data: asset.data).map { String(format: "%02x", $0) }.joined()
            let path = "merchandise/imports/20261016/\(asset.pieceID)-\(asset.side)-\(hash).jpg"
            let reference = Storage.storage().reference().child(path)
            do {
                let existing = try await reference.getMetadata()
                guard existing.customMetadata?["sha256"] == hash else {
                    throw failure("Eine Produktbild-Datei ist anders belegt. Es wurde nichts überschrieben.")
                }
            } catch {
                let nsError = error as NSError
                guard nsError.domain == StorageErrorDomain,
                      nsError.code == StorageErrorCode.objectNotFound.rawValue else { throw error }
                try requireSession(uid)
                let metadata = StorageMetadata()
                metadata.contentType = "image/jpeg"
                metadata.cacheControl = "public,max-age=31536000,immutable"
                metadata.customMetadata = ["sha256": hash]
                _ = try await reference.putDataAsync(asset.data, metadata: metadata)
            }
            try requireSession(uid)
            let url = try await reference.downloadURL()
            try requireSession(uid)
            urls[asset.pieceID, default: []].append(url.absoluteString)
        }
        return urls
    }

    private func requireSession(_ uid: String) throws {
        try Task.checkCancellation()
        guard Auth.auth().currentUser?.uid == uid else {
            throw failure("Konto geändert. Import abgebrochen; bereits übertragene Bilder bleiben für einen erneuten Versuch erhalten.")
        }
    }

    private func failure(_ message: String) -> NSError {
        NSError(domain: "MerchImageImport", code: 409, userInfo: [NSLocalizedDescriptionKey: message])
    }
}
