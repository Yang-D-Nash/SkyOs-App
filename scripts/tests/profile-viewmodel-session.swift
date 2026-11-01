import Foundation

private final class MemoryProfileObservation: UserProfileObservation {
    var removed = false
    func remove() { removed = true }
}
private final class MemoryProfile: UserProfileServicing {
    var callbacks: [(Result<[ProfileGalleryItem], Error>) -> Void] = []
    var tokens: [MemoryProfileObservation] = []
    var uploads: [CheckedContinuation<String, Error>] = []
    var deletes = 0
    func observeGallery(for userId: String, onChange: @escaping (Result<[ProfileGalleryItem], Error>) -> Void) -> any UserProfileObservation {
        callbacks.append(onChange)
        let token = MemoryProfileObservation(); tokens.append(token); return token
    }
    func uploadAvatar(userId: String, imageData: Data) async throws -> String {
        try await withCheckedThrowingContinuation { uploads.append($0) }
    }
    func uploadGalleryData(userId: String, data: Data, type: ProfileMediaType, fileExtension: String, mimeType: String?, title: String, caption: String?) async throws {}
    func uploadGalleryFile(userId: String, fileURL: URL, type: ProfileMediaType, mimeType: String?, title: String, caption: String?) async throws {}
    func deleteAvatar(userId: String) async throws { deletes += 1 }
    func deleteGalleryItem(userId: String, item: ProfileGalleryItem) async throws { deletes += 1 }
}
@main struct ProfileViewModelSessionChecks {
    @MainActor static func main() async {
        var a = User(email: "a@example.invalid", username: "A", registrationDate: Date())
        a.id = "A"
        var b = User(email: "b@example.invalid", username: "B", registrationDate: Date())
        b.id = "B"
        let auth = AuthManager(a)
        let service = MemoryProfile()
        let model = UserProfileViewModel(authManager: auth, service: service)
        model.setEditing(true); model.usernameDraft = "Unsent A edit"
        model.configure(user: a)
        precondition(model.usernameDraft == "Unsent A edit" && service.callbacks.count == 1)
        let old = Task { await model.uploadAvatar(data: Data([1])) }
        while service.uploads.count < 1 { await Task.yield() }
        auth.userSession = b; model.configure(user: b)
        precondition(!model.isEditing && !model.isUploadingAvatar && model.usernameDraft == "B")
        precondition(service.tokens[0].removed)
        let privateA = ProfileGalleryItem(id: "a-picture", ownerId: "A", type: "image", title: "A private",
            mediaURL: "", createdAt: Date())
        service.callbacks[0](.success([privateA]))
        for _ in 0..<8 { await Task.yield() }
        precondition(model.galleryItems.isEmpty)
        let fresh = Task { await model.uploadAvatar(data: Data([2])) }
        while service.uploads.count < 2 { await Task.yield() }
        service.uploads[0].resume(returning: "old-avatar")
        await old.value
        precondition(model.currentUser?.id == "B" && model.isUploadingAvatar && !model.showToast && auth.refreshes == 0)
        service.uploads[1].resume(returning: "new-avatar")
        await fresh.value
        precondition(!model.isUploadingAvatar && model.currentUser?.id == "B" && auth.refreshes == 1)
        await model.deleteGalleryItem(privateA)
        precondition(service.deletes == 0)
        print("Production profile ViewModel: draft retention, auth reset, removed listener/late callback, old upload rejection, new busy isolation, foreign deletion blocked. Memory auth/service; no Firestore/OS picker validation.")
    }
}
