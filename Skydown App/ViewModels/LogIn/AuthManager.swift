//
//  AuthManager.swift
//  Skydown App
//
//  Created by Yang D. Nash on 29.07.25.
//

import Foundation
import Combine

@MainActor
class AuthManager: ObservableObject {
    private var sessionGeneration = UUID()
    private let sessionIdentitySubject = PassthroughSubject<(userID: String?, epoch: UUID), Never>()
    /// Read-only lifecycle identity, not an authentication token or permission grant.
    var currentSessionIdentity: UUID { sessionGeneration }
    /// Emitted after didSet so consumers cannot combine a new UID with the previous epoch.
    var sessionIdentityChanges: AnyPublisher<(userID: String?, epoch: UUID), Never> {
        sessionIdentitySubject.prepend((userID: userSession?.id, epoch: sessionGeneration)).eraseToAnyPublisher()
    }
    @Published var userSession: User? {
        didSet {
            if oldValue?.id != userSession?.id || oldValue?.email != userSession?.email ||
                oldValue?.role != userSession?.role || oldValue?.isAdmin != userSession?.isAdmin {
                sessionGeneration = UUID()
                OwnerSessionContext.invalidate()
            }
            sessionIdentitySubject.send((userID: userSession?.id, epoch: sessionGeneration))
        }
    }
    private let authService: AuthServicing
    private var authStateCancellation: (() -> Void)?
    private let sessionCache = CachedAuthSessionStore()
    private let pushTokenSyncService: PushTokenSyncServicing

    init(
        authService: AuthServicing = FirebaseAuthService(),
        pushTokenSyncService: PushTokenSyncServicing = PushTokenSyncService.shared
    ) {
        self.authService = authService
        self.pushTokenSyncService = pushTokenSyncService
        self.userSession = sessionCache.load()
        observeAuthState()
    }

    deinit {
        authStateCancellation?()
    }

    private func observeAuthState() {
        authStateCancellation = authService.observeAuthState { [weak self] user in
            self?.userSession = user
            self?.sessionCache.store(user)
            Task { @MainActor [weak self] in
                await self?.pushTokenSyncService.syncIfPossible(userID: user?.id)
            }
        }
    }

    func signOut() async {
        do {
            try authService.signOut()
            userSession = nil
            sessionCache.clear()
        } catch {
            skydownDebugLog("Fehler beim Abmelden: \(error.localizedDescription)")
        }
    }

    func deleteAccount() async throws {
        let deletingUID = userSession?.id
        try await authService.deleteCurrentAccount()
        guard userSession?.id == deletingUID || userSession == nil else { return }
        userSession = nil
        sessionCache.clear()
    }

    private var lastRefresh: (identity: UUID, at: Date)?

    /// `maxAge` is for passive callers (tab/screen appearance): they reuse a refresh of the same session
    /// that is younger than `maxAge`. Callers after a purchase, login or profile change keep the default 0.
    @discardableResult
    func refreshCurrentUser(maxAge: TimeInterval = 0) async -> User? {
        let identity = sessionGeneration
        if maxAge > 0, let lastRefresh, lastRefresh.identity == identity,
           Date().timeIntervalSince(lastRefresh.at) < maxAge {
            return userSession
        }
        do {
            let refreshed = try await authService.fetchCurrentUser()
            guard identity == sessionGeneration else { return userSession }
            userSession = refreshed
            lastRefresh = (sessionGeneration, Date())
            sessionCache.store(userSession)
            await pushTokenSyncService.syncIfPossible(userID: userSession?.id)
            return userSession
        } catch {
            skydownDebugLog("Fehler beim Laden des Profils: \(error.localizedDescription)")
            return userSession
        }
    }

    func updateProfile(
        username: String,
        whatsApp: String?,
        profileTagline: String?,
        profileBio: String?,
        instagramHandle: String?
    ) async throws {
        guard let uid = userSession?.id else { throw CancellationError() }
        let identity = sessionGeneration
        let updated = try await authService.updateCurrentProfile(
            username: username,
            whatsApp: whatsApp,
            profileTagline: profileTagline,
            profileBio: profileBio,
            instagramHandle: instagramHandle
        )
        guard identity == sessionGeneration, updated.id == uid else { throw CancellationError() }
        userSession = updated
        sessionCache.store(userSession)
    }

    func updateCurrentAIAccessEnabled(_ enabled: Bool) async throws {
        guard let uid = userSession?.id else { throw CancellationError() }
        let identity = sessionGeneration
        let updated = try await authService.updateCurrentAIAccessEnabled(enabled)
        guard identity == sessionGeneration, updated.id == uid else { throw CancellationError() }
        userSession = updated
        sessionCache.store(userSession)
    }
}

private struct CachedAuthSessionPayload: Codable {
    var id: String?
    var email: String
    var username: String
    var profileImageURL: String?
    var whatsApp: String?
    var profileTagline: String?
    var profileBio: String?
    var instagramHandle: String?
    var registrationDate: Date
    var isAdmin: Bool
    var role: String
    var quotaPlan: String
    var aiAccessEnabled: Bool
    var aiConsentGiven: Bool?
    var aiTextRequestsPerDay: Int
    var aiVisualRequestsPerDay: Int
    var aiAgentRequestsPerDay: Int
    var aiHistoryRetentionDays: Int
    var aiSubscriptionStatus: String?
    var aiSubscriptionPlan: String?
    var aiSubscriptionCurrentPeriodEndEpochSeconds: Int?
    var aiSubscriptionCheckoutExpiresAtEpochSeconds: Int?
    var aiSubscriptionCancelAtPeriodEnd: Bool?
    var aiSubscriptionProvider: String?
    var aiSubscriptionSourcePlatform: String?
    var aiSubscriptionProductID: String?
    var canManageMusicCatalog: Bool
    var canManageVideoCatalog: Bool
    var canModerateProfiles: Bool

    init(user: User) {
        self.id = user.id
        self.email = user.email
        self.username = user.username
        self.profileImageURL = user.profileImageURL
        self.whatsApp = user.whatsApp
        self.profileTagline = user.profileTagline
        self.profileBio = user.profileBio
        self.instagramHandle = user.instagramHandle
        self.registrationDate = user.registrationDate
        self.isAdmin = user.isAdmin
        self.role = user.role
        self.quotaPlan = user.quotaPlan
        self.aiAccessEnabled = user.aiAccessEnabled
        self.aiConsentGiven = user.aiConsentGiven
        self.aiTextRequestsPerDay = user.aiTextRequestsPerDay
        self.aiVisualRequestsPerDay = user.aiVisualRequestsPerDay
        self.aiAgentRequestsPerDay = user.aiAgentRequestsPerDay
        self.aiHistoryRetentionDays = user.aiHistoryRetentionDays
        self.aiSubscriptionStatus = user.aiSubscriptionStatus
        self.aiSubscriptionPlan = user.aiSubscriptionPlan
        self.aiSubscriptionCurrentPeriodEndEpochSeconds = user.aiSubscriptionCurrentPeriodEndEpochSeconds
        self.aiSubscriptionCheckoutExpiresAtEpochSeconds = user.aiSubscriptionCheckoutExpiresAtEpochSeconds
        self.aiSubscriptionCancelAtPeriodEnd = user.aiSubscriptionCancelAtPeriodEnd
        self.aiSubscriptionProvider = user.aiSubscriptionProvider
        self.aiSubscriptionSourcePlatform = user.aiSubscriptionSourcePlatform
        self.aiSubscriptionProductID = user.aiSubscriptionProductID
        self.canManageMusicCatalog = user.canManageMusicCatalog
        self.canManageVideoCatalog = user.canManageVideoCatalog
        self.canModerateProfiles = user.canModerateProfiles
    }

    func makeUser() -> User {
        User(
            id: id,
            email: email,
            username: username,
            profileImageURL: profileImageURL,
            whatsApp: whatsApp,
            profileTagline: profileTagline,
            profileBio: profileBio,
            instagramHandle: instagramHandle,
            registrationDate: registrationDate,
            isAdmin: isAdmin,
            role: role,
            quotaPlan: quotaPlan,
            aiAccessEnabled: aiAccessEnabled,
            aiConsentGiven: aiConsentGiven ?? (UserRole.resolve(from: role, isAdmin: isAdmin, email: email) == .owner),
            aiTextRequestsPerDay: aiTextRequestsPerDay,
            aiVisualRequestsPerDay: aiVisualRequestsPerDay,
            aiAgentRequestsPerDay: aiAgentRequestsPerDay,
            aiHistoryRetentionDays: aiHistoryRetentionDays,
            aiSubscriptionStatus: aiSubscriptionStatus,
            aiSubscriptionPlan: aiSubscriptionPlan,
            aiSubscriptionCurrentPeriodEndEpochSeconds: aiSubscriptionCurrentPeriodEndEpochSeconds,
            aiSubscriptionCheckoutExpiresAtEpochSeconds: aiSubscriptionCheckoutExpiresAtEpochSeconds,
            aiSubscriptionCancelAtPeriodEnd: aiSubscriptionCancelAtPeriodEnd ?? false,
            aiSubscriptionProvider: aiSubscriptionProvider,
            aiSubscriptionSourcePlatform: aiSubscriptionSourcePlatform,
            aiSubscriptionProductID: aiSubscriptionProductID,
            canManageMusicCatalog: canManageMusicCatalog,
            canManageVideoCatalog: canManageVideoCatalog,
            canModerateProfiles: canModerateProfiles
        )
    }
}

private final class CachedAuthSessionStore {
    private let defaults: UserDefaults
    private let cacheKey = "skydown.cached.auth.session"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> User? {
        guard let data = defaults.data(forKey: cacheKey),
              let payload = try? decoder.decode(CachedAuthSessionPayload.self, from: data) else {
            return nil
        }

        return payload.makeUser()
    }

    func store(_ user: User?) {
        guard let user else {
            clear()
            return
        }

        guard let data = try? encoder.encode(CachedAuthSessionPayload(user: user)) else {
            return
        }

        defaults.set(data, forKey: cacheKey)
    }

    func clear() {
        defaults.removeObject(forKey: cacheKey)
    }
}
