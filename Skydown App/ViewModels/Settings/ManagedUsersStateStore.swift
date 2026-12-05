import Foundation
import Combine

protocol AdminUserManagementServicing {
    func observeUsers(_ onChange: @escaping @MainActor (Result<[User], Error>) -> Void) -> () -> Void
    func updateUser(_ user: User) async throws
    func deleteUser(uid: String) async throws
}

@MainActor
final class AdminUserManagementStore: ObservableObject {
    static let shared = AdminUserManagementStore()

    @Published private(set) var users: [User] = []
    @Published private(set) var lastErrorMessage: String?

    private let service: AdminUserManagementServicing
    private var stopObserving: (() -> Void)?
    private var isObserving = false
    private var generation = UUID()
    private var ownerObserver: NSObjectProtocol?

    init(service: AdminUserManagementServicing = FirestoreAdminUserManagementService()) {
        self.service = service
        ownerObserver = OwnerSessionContext.observe { [weak self] in
            self?.configureObservation(isAdmin: false)
            self?.lastErrorMessage = "Konto oder Berechtigung geändert. Verwaltung neu öffnen; Serverstand vor Wiederholung prüfen."
        }
    }

    func configureObservation(isAdmin: Bool) {
        guard isAdmin else {
            generation = UUID()
            stopObserving?()
            stopObserving = nil
            isObserving = false
            users = []
            lastErrorMessage = nil
            return
        }

        guard !isObserving else { return }
        isObserving = true
        let attempt = UUID()
        generation = attempt
        stopObserving?()
        stopObserving = service.observeUsers { [weak self] result in
            guard let self, self.isObserving, self.generation == attempt else { return }

            switch result {
            case .success(let users):
                self.users = users
                self.lastErrorMessage = nil
            case .failure(let error):
                if MerchOwnerAccessFailure.isDenied(error) { OwnerSessionContext.invalidate(); return }
                self.lastErrorMessage = error.localizedDescription
            }
        }
    }

    func save(_ user: User) async throws {
        guard isObserving else { throw CancellationError() }
        let attempt = generation
        do { try await service.updateUser(user) }
        catch {
            guard isObserving, generation == attempt else { throw CancellationError() }
            throw error
        }
        guard isObserving, generation == attempt else { throw CancellationError() }
    }

    func delete(_ user: User) async throws {
        guard isObserving, let uid = user.id, !uid.isEmpty, !user.isPlatformOwner else { throw CancellationError() }
        let attempt = generation
        do { try await service.deleteUser(uid: uid) }
        catch {
            guard isObserving, generation == attempt else { throw CancellationError() }
            throw error
        }
        guard isObserving, generation == attempt else { throw CancellationError() }
    }

    deinit {
        stopObserving?()
        if let ownerObserver { NotificationCenter.default.removeObserver(ownerObserver) }
    }
}
