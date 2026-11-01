import Foundation

protocol UserProfileObservation: AnyObject { func remove() }

protocol UserProfileServicing {
    @discardableResult
    func observeGallery(for userId: String, onChange: @escaping (Result<[ProfileGalleryItem], Error>) -> Void) -> any UserProfileObservation
    func uploadAvatar(userId: String, imageData: Data) async throws -> String
    func uploadGalleryData(userId: String, data: Data, type: ProfileMediaType, fileExtension: String,
                           mimeType: String?, title: String, caption: String?) async throws
    func uploadGalleryFile(userId: String, fileURL: URL, type: ProfileMediaType, mimeType: String?, title: String, caption: String?) async throws
    func deleteAvatar(userId: String) async throws
    func deleteGalleryItem(userId: String, item: ProfileGalleryItem) async throws
}
