import Foundation
import Combine

// AuthManager is the fixture here; the real profile ViewModel/models/protocol are compiled.
// This is not an AuthManager/Firestore SDK test.
enum ToastStyle { case success, error, info }
@MainActor final class AuthManager {
    var userSession: User?
    var refreshes = 0
    init(_ user: User) { userSession = user }
    @discardableResult func refreshCurrentUser() async -> User? { refreshes += 1; return userSession }
    func updateProfile(username: String, whatsApp: String?, profileTagline: String?, profileBio: String?, instagramHandle: String?) async throws {
        fatalError("Profile write not used in this test")
    }
    func updateCurrentAIAccessEnabled(_ enabled: Bool) async throws { fatalError("AI access write forbidden") }
}
final class FirebaseUserProfileService: UserProfileServicing {
    func observeGallery(for userId: String, onChange: @escaping (Result<[ProfileGalleryItem], Error>) -> Void) -> any UserProfileObservation {
        fatalError("Default network service forbidden")
    }
    func uploadAvatar(userId: String, imageData: Data) async throws -> String { fatalError("Network forbidden") }
    func uploadGalleryData(userId: String, data: Data, type: ProfileMediaType, fileExtension: String, mimeType: String?, title: String, caption: String?) async throws { fatalError("Network forbidden") }
    func uploadGalleryFile(userId: String, fileURL: URL, type: ProfileMediaType, mimeType: String?, title: String, caption: String?) async throws { fatalError("Network forbidden") }
    func deleteAvatar(userId: String) async throws { fatalError("Network forbidden") }
    func deleteGalleryItem(userId: String, item: ProfileGalleryItem) async throws { fatalError("Network forbidden") }
}
