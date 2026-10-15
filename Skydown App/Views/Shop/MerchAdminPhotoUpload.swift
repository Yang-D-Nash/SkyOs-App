import Foundation
import SwiftUI
import FirebaseAuth
import FirebaseStorage
import PhotosUI
import ImageIO
import UIKit

enum MerchAdminPhotoUpload {
    @MainActor static func upload(_ photo: PhotosPickerItem) async throws -> URL {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw NSError(domain: "MerchImage", code: 401, userInfo: [NSLocalizedDescriptionKey: "Bitte zuerst anmelden."])
        }
        guard let data = try await photo.loadTransferable(type: Data.self), data.count <= 20 * 1024 * 1024 else {
            throw NSError(domain: "MerchImage", code: 400, userInfo: [NSLocalizedDescriptionKey: "Bitte ein Bild mit maximal 20 MB auswählen."])
        }
        let jpeg = try await Task.detached(priority: .userInitiated) {
            guard let source = CGImageSourceCreateWithData(data as CFData, nil),
                  let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                    kCGImageSourceCreateThumbnailFromImageAlways: true,
                    kCGImageSourceCreateThumbnailWithTransform: true,
                    kCGImageSourceThumbnailMaxPixelSize: 2048,
                  ] as CFDictionary),
                  let jpeg = UIImage(cgImage: thumbnail).jpegData(compressionQuality: 0.85) else {
                throw NSError(domain: "MerchImage", code: 400, userInfo: [NSLocalizedDescriptionKey: "Das Bild konnte nicht verarbeitet werden."])
            }
            return jpeg
        }.value
        guard Auth.auth().currentUser?.uid == uid else {
            throw NSError(domain: "MerchImage", code: 401, userInfo: [NSLocalizedDescriptionKey: "Das angemeldete Konto hat sich geändert."])
        }
        let reference = Storage.storage().reference().child("merchandise/images/\(UUID().uuidString).jpg")
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            reference.putData(jpeg, metadata: metadata) { _, error in
                if let error { continuation.resume(throwing: error) }
                else { continuation.resume() }
            }
        }
        let url = try await reference.downloadURL()
        guard Auth.auth().currentUser?.uid == uid else {
            throw NSError(domain: "MerchImage", code: 401, userInfo: [NSLocalizedDescriptionKey: "Das angemeldete Konto hat sich geändert. Bitte den Editor neu öffnen."])
        }
        return url
    }
}
