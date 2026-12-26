import Foundation
import Combine

@MainActor
final class UserProfileViewModel: ObservableObject {
    @Published private(set) var currentUser: User?
    @Published private(set) var galleryItems: [ProfileGalleryItem] = []
    @Published private(set) var accountRevision = 0
    @Published var isEditing: Bool
    @Published var usernameDraft = ""
    @Published var whatsAppDraft = ""
    @Published var taglineDraft = ""
    @Published var bioDraft = ""
    @Published var instagramDraft = ""
    @Published var aiAccessEnabledDraft = false
    @Published var isSavingProfile = false
    @Published var isUploadingAvatar = false
    @Published var isUploadingMedia = false
    @Published var showToast = false
    @Published var toastMessage = ""
    @Published var toastStyle: ToastStyle = .success

    private let authManager: AuthManager
    private let service: UserProfileServicing
    private var galleryListener: (any UserProfileObservation)?
    private var sessionGeneration = UUID()
    private var hasConfigured = false
    #if DEBUG
    private var usesLocalGalleryFixture: Bool {
        ProcessInfo.processInfo.arguments.contains("-ui_test_gallery_confirmation")
    }
    #endif

    init(
        authManager: AuthManager,
        service: UserProfileServicing = FirebaseUserProfileService(),
        startsInEditMode: Bool = false
    ) {
        self.authManager = authManager
        self.service = service
        self.isEditing = startsInEditMode
        configure(user: authManager.userSession)
    }

    deinit {
        galleryListener?.remove()
    }

    var filteredItems: [ProfileGalleryItem] {
        galleryItems
    }

    var imageCount: Int {
        galleryItems.filter { $0.mediaType == .image }.count
    }

    var canEditCurrentProfile: Bool {
        guard let session = authManager.userSession else { return false }
        guard let profile = currentUser else { return false }

        let sessionId = profileSubjectId(session)
        let profileId = profileSubjectId(profile)
        if let sessionId, let profileId {
            return sessionId == profileId
        }

        // Own profile sheet: ids can briefly be unset during hydration; fall back to email.
        return normalizedEmail(session.email) == normalizedEmail(profile.email)
    }

    private func profileSubjectId(_ user: User) -> String? {
        let raw = user.id?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return raw.isEmpty ? nil : raw
    }

    private func normalizedEmail(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    func configure(user: User?) {
        let changed = currentUser?.id != user?.id || currentUser?.email != user?.email
        if changed {
            sessionGeneration = UUID()
            accountRevision += 1
            isSavingProfile = false; isUploadingAvatar = false; isUploadingMedia = false
            showToast = false; toastMessage = ""
            if hasConfigured { isEditing = false }
        }
        currentUser = user
        if changed || !isEditing || !hasConfigured { syncDrafts(from: user) }
        if changed || !hasConfigured { observeGallery(for: user?.id) }
        hasConfigured = true
    }

    private func isCurrent(_ uid: String, _ identity: UUID) -> Bool {
        identity == sessionGeneration && currentUser?.id == uid && authManager.userSession?.id == uid
    }

    func setEditing(_ value: Bool) {
        isEditing = value
        if value {
            syncDrafts(from: currentUser)
        }
    }

    func saveProfile() async {
        guard !isSavingProfile, let uid = currentUser?.id, canEditCurrentProfile else { return }
        let identity = sessionGeneration

        let trimmedUsername = usernameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUsername.isEmpty else {
            showError(AppLocalized.text("profile.validation.username_required", fallback: "Choose a username for your account."))
            return
        }

        isSavingProfile = true
        defer { if isCurrent(uid, identity) { isSavingProfile = false } }

        do {
            try await authManager.updateProfile(
                username: trimmedUsername,
                whatsApp: whatsAppDraft,
                profileTagline: taglineDraft,
                profileBio: bioDraft,
                instagramHandle: instagramDraft
            )
            guard isCurrent(uid, identity) else { return }
            if authManager.userSession?.aiAccessEnabled != aiAccessEnabledDraft {
                try await authManager.updateCurrentAIAccessEnabled(aiAccessEnabledDraft)
                guard isCurrent(uid, identity) else { return }
            }
            currentUser = authManager.userSession
            syncDrafts(from: authManager.userSession)
            isEditing = false
            showSuccess("Profil gespeichert.")
        } catch {
            guard isCurrent(uid, identity) else { return }
            showError(error.localizedDescription)
        }
    }

    func uploadAvatar(data: Data) async {
        guard !isUploadingAvatar, let userId = currentUser?.id, canEditCurrentProfile else { return }
        let identity = sessionGeneration
        isUploadingAvatar = true
        defer { if isCurrent(userId, identity) { isUploadingAvatar = false } }

        do {
            _ = try await service.uploadAvatar(userId: userId, imageData: data)
            guard isCurrent(userId, identity) else { return }
            await authManager.refreshCurrentUser()
            guard isCurrent(userId, identity) else { return }
            currentUser = authManager.userSession
            showSuccess("Profilbild aktualisiert.")
        } catch {
            guard isCurrent(userId, identity) else { return }
            showError(error.localizedDescription)
        }
    }

    func uploadGalleryImage(data: Data) async {
        await uploadGalleryData(
            data,
            type: .image,
            fileExtension: "jpg",
            mimeType: "image/jpeg",
            title: defaultTitle(for: .image)
        )
    }

    private func uploadGalleryData(
        _ data: Data,
        type: ProfileMediaType,
        fileExtension: String,
        mimeType: String?,
        title: String
    ) async {
        guard !isUploadingMedia, let userId = currentUser?.id, canEditCurrentProfile else { return }
        let identity = sessionGeneration
        isUploadingMedia = true
        defer { if isCurrent(userId, identity) { isUploadingMedia = false } }

        do {
            try await service.uploadGalleryData(
                userId: userId,
                data: data,
                type: type,
                fileExtension: fileExtension,
                mimeType: mimeType,
                title: title,
                caption: nil
            )
            guard isCurrent(userId, identity) else { return }
            showSuccess(uploadSuccessMessage(for: type))
        } catch {
            guard isCurrent(userId, identity) else { return }
            showError(error.localizedDescription)
        }
    }

    func deleteAvatar() async {
        guard !isUploadingAvatar, let userId = currentUser?.id, canEditCurrentProfile else { return }
        let identity = sessionGeneration
        isUploadingAvatar = true
        defer { if isCurrent(userId, identity) { isUploadingAvatar = false } }

        do {
            try await service.deleteAvatar(userId: userId)
            guard isCurrent(userId, identity) else { return }
            await authManager.refreshCurrentUser()
            guard isCurrent(userId, identity) else { return }
            currentUser = authManager.userSession
            showSuccess("Profilbild entfernt.")
        } catch {
            guard isCurrent(userId, identity) else { return }
            showError(error.localizedDescription)
        }
    }

    func deleteGalleryItem(_ item: ProfileGalleryItem) async {
        #if DEBUG
        if usesLocalGalleryFixture {
            galleryItems.removeAll { $0.id == item.id }
            return
        }
        #endif
        guard !isUploadingMedia, let userId = currentUser?.id, canEditCurrentProfile else { return }
        guard item.ownerId == userId else { return }
        let identity = sessionGeneration
        isUploadingMedia = true
        defer { if isCurrent(userId, identity) { isUploadingMedia = false } }

        do {
            try await service.deleteGalleryItem(userId: userId, item: item)
            guard isCurrent(userId, identity) else { return }
            galleryItems.removeAll { $0.id == item.id }
            showSuccess("Bild entfernt.")
        } catch {
            guard isCurrent(userId, identity) else { return }
            showError(error.localizedDescription)
        }
    }

    func reportUploadError(_ error: Error) {
        showError(error.localizedDescription)
    }

    private func observeGallery(for userId: String?) {
        let identity = sessionGeneration
        galleryListener?.remove()
        galleryItems = []
        #if DEBUG
        if usesLocalGalleryFixture {
            galleryItems = ["first", "second"].map { (id: String) in
                ProfileGalleryItem(id: id, ownerId: userId ?? "fixture", type: "image",
                                   title: "Local gallery \(id) — behind the scenes at the studio",
                                   caption: "A quiet moment between recording sessions and preparing the next release.",
                                   mediaURL: "", createdAt: Date())
            }
            return
        }
        #endif

        guard let userId, !userId.isEmpty else { return }
        galleryListener = service.observeGallery(for: userId) { [weak self] result in
            guard let self else { return }
            Task { @MainActor in
                guard self.isCurrent(userId, identity) else { return }
                switch result {
                case .success(let items):
                    self.galleryItems = items
                case .failure(let error):
                    self.showError(error.localizedDescription)
                }
            }
        }
    }

    private func syncDrafts(from user: User?) {
        usernameDraft = user?.username ?? ""
        whatsAppDraft = user?.whatsApp ?? ""
        taglineDraft = user?.profileTagline ?? ""
        bioDraft = user?.profileBio ?? ""
        instagramDraft = user?.instagramHandle ?? ""
        aiAccessEnabledDraft = user?.aiAccessEnabled ?? false
    }

    private func defaultTitle(for type: ProfileMediaType) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM HH:mm"
        switch type {
        case .image:
            return "Bild \(formatter.string(from: .now))"
        }
    }

    private func showSuccess(_ message: String) {
        toastMessage = message
        toastStyle = .success
        showToast = true
    }

    private func uploadSuccessMessage(for type: ProfileMediaType) -> String {
        switch type {
        case .image:
            return "Bild hochgeladen."
        }
    }

    private func showError(_ message: String) {
        toastMessage = message
        toastStyle = .error
        showToast = true
    }
}
