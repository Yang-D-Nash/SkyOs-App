import Foundation
import AuthenticationServices
import CryptoKit
import FirebaseAppCheck
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import FirebaseFunctions
import GoogleSignIn
import Security
import UIKit

protocol AuthServicing {
    func observeAuthState(_ onChange: @escaping @MainActor (User?) -> Void) -> () -> Void
    func signIn(email: String, password: String) async throws
    func signInWithApple(
        preferredUsername: String?,
        registrationConsent: RegistrationLegalConsent?
    ) async throws
    func signInWithGoogle(
        preferredUsername: String?,
        registrationConsent: RegistrationLegalConsent?
    ) async throws
    func register(
        username: String,
        email: String,
        whatsApp: String,
        password: String,
        registrationConsent: RegistrationLegalConsent
    ) async throws
    func updateCurrentProfile(
        username: String,
        whatsApp: String?,
        profileTagline: String?,
        profileBio: String?,
        instagramHandle: String?
    ) async throws -> User
    func updateCurrentAIAccessEnabled(_ enabled: Bool) async throws -> User
    func signOut() throws
    func deleteCurrentAccount() async throws
    func fetchCurrentUser() async throws -> User?
}

extension AuthServicing {
    func signInWithApple() async throws {
        try await signInWithApple(preferredUsername: nil, registrationConsent: nil)
    }

    func signInWithGoogle() async throws {
        try await signInWithGoogle(preferredUsername: nil, registrationConsent: nil)
    }
}

struct RegistrationLegalConsent: Sendable {
    var acceptedTerms: Bool
    var acceptedPrivacyPolicy: Bool
    var aiConsentEnabled: Bool
    var legalVersionLabel: String
    var consentSource: String

    var isValid: Bool {
        acceptedTerms &&
        acceptedPrivacyPolicy &&
        !normalizedLegalVersionLabel.isEmpty &&
        !normalizedConsentSource.isEmpty
    }

    var normalizedLegalVersionLabel: String {
        legalVersionLabel.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var normalizedConsentSource: String {
        consentSource.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

enum AuthServiceError: LocalizedError {
    case missingGoogleClientID
    case missingPresentingViewController
    case missingGoogleIDToken
    case missingAppleIDToken
    case unsupportedAppleCredential
    case appleNonceGenerationFailed

    var errorDescription: String? {
        switch self {
        case .missingGoogleClientID:
            return "Google Sign-In ist noch nicht vollständig konfiguriert. Lade eine aktuelle GoogleService-Info.plist mit CLIENT_ID herunter."
        case .missingPresentingViewController:
            return "Die Anmeldung konnte nicht gestartet werden."
        case .missingGoogleIDToken:
            return "Google Sign-In hat kein gültiges Token geliefert."
        case .missingAppleIDToken:
            return "Sign in with Apple hat kein gültiges Token geliefert."
        case .unsupportedAppleCredential:
            return "Sign in with Apple hat keine verwendbaren Zugangsdaten geliefert."
        case .appleNonceGenerationFailed:
            return "Sign in with Apple konnte nicht sicher vorbereitet werden."
        }
    }
}

final class FirebaseAuthService: AuthServicing {
    private static let claimsSyncCooldown: TimeInterval = 60 * 60
    private static let claimsSyncTimestampKeyPrefix = "skydown.auth.claimsSync.lastAttempt."

    private let auth: Auth
    private let firestore: Firestore
    private let functions: Functions
    private var currentUserAccessListener: ListenerRegistration?
    private var currentUserAccessFingerprint: String?

    init(
        auth: Auth = Auth.auth(),
        firestore: Firestore = Firestore.firestore(),
        functions: Functions = Functions.functions(region: "us-central1")
    ) {
        self.auth = auth
        self.firestore = firestore
        self.functions = functions
    }

    func observeAuthState(_ onChange: @escaping @MainActor (User?) -> Void) -> () -> Void {
        let handle = auth.addStateDidChangeListener { [weak self] _, firebaseUser in
            guard let self else { return }
            self.resetCurrentUserAccessObservation()

            Task {
                if let firebaseUser {
                    let expectedUID = firebaseUser.uid
                    let user = await self.currentSessionUser(for: firebaseUser)
                    guard self.auth.currentUser?.uid == expectedUID else { return }
                    self.startCurrentUserAccessObservation(
                        for: firebaseUser,
                        baseline: self.sessionAccessFingerprint(for: user),
                        onChange: onChange
                    )
                    await onChange(user)
                } else {
                    await onChange(nil)
                }
            }
        }

        return { [weak self, weak auth] in
            auth?.removeStateDidChangeListener(handle)
            self?.resetCurrentUserAccessObservation()
        }
    }

    func signIn(email: String, password: String) async throws {
        let result = try await auth.signIn(withEmail: email, password: password)
        await syncSessionClaimsIfPossible(for: result.user)
        await syncUserDocumentIfPossible(for: result.user)
    }

    func signInWithApple(
        preferredUsername: String? = nil,
        registrationConsent: RegistrationLegalConsent? = nil
    ) async throws {
        let presentationAnchor: ASPresentationAnchor = try await MainActor.run {
            guard let presentingViewController = topViewController(),
                  let presentationAnchor = presentingViewController.view.window else {
                throw AuthServiceError.missingPresentingViewController
            }
            return presentationAnchor
        }

        let rawNonce = try AppleSignInCoordinator.randomNonceString()
        let hashedNonce = AppleSignInCoordinator.sha256(rawNonce)
        let appleCredential: ASAuthorizationAppleIDCredential

        do {
            appleCredential = try await AppleSignInCoordinator(
                presentationAnchor: presentationAnchor
            ).signIn(nonce: hashedNonce)
        } catch {
            throw readableAppleSignInError(error)
        }

        guard let identityToken = appleCredential.identityToken,
              let idToken = String(data: identityToken, encoding: .utf8) else {
            throw AuthServiceError.missingAppleIDToken
        }

        let credential = OAuthProvider.appleCredential(
            withIDToken: idToken,
            rawNonce: rawNonce,
            fullName: appleCredential.fullName
        )
        let authResult = try await auth.signIn(with: credential)
        let isNewUser = authResult.additionalUserInfo?.isNewUser ?? false
        let displayName = Self.appleDisplayName(from: appleCredential.fullName)
        let fallbackEmail = authResult.user.email?.trimmedNilIfEmpty
            ?? appleCredential.email?.trimmedNilIfEmpty
            ?? ""
        let resolvedUsername = Self.sanitizedUsername(
            preferredUsername,
            authUserDisplayName: displayName,
            fallbackEmail: fallbackEmail
        )

        if authResult.user.displayName?.trimmedNilIfEmpty == nil,
           let displayName {
            let changeRequest = authResult.user.createProfileChangeRequest()
            changeRequest.displayName = displayName
            try? await changeRequest.commitChanges()
        }

        if isNewUser, let registrationConsent, registrationConsent.isValid {
            do {
                try await syncUserDocument(
                    for: authResult.user,
                    preferredUsername: resolvedUsername,
                    registrationConsent: registrationConsent
                )
            } catch {
                let userDoc = try? await firestore.collection("users").document(authResult.user.uid).getDocument()
                if userDoc?.exists == true {
                    _ = try? await authResult.user.getIDToken(forcingRefresh: true)
                    return
                }
                try? await authResult.user.delete()
                try? auth.signOut()
                throw readableRegistrationBootstrapError(error)
            }
            return
        }

        if isNewUser {
            try? await authResult.user.delete()
            try? auth.signOut()
            throw NSError(
                domain: "FirebaseAuthService",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "Bitte nutze den Registrieren-Flow und bestätige AGB sowie Datenschutz."]
            )
        }

        await syncUserDocumentIfPossible(for: authResult.user, preferredUsername: resolvedUsername)
    }

    func signInWithGoogle(
        preferredUsername: String? = nil,
        registrationConsent: RegistrationLegalConsent? = nil
    ) async throws {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            throw AuthServiceError.missingGoogleClientID
        }

        guard let presentingViewController = topViewController() else {
            throw AuthServiceError.missingPresentingViewController
        }

        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presentingViewController)

        guard let idToken = result.user.idToken?.tokenString else {
            throw AuthServiceError.missingGoogleIDToken
        }

        let credential = GoogleAuthProvider.credential(
            withIDToken: idToken,
            accessToken: result.user.accessToken.tokenString
        )
        let authResult = try await auth.signIn(with: credential)
        let isNewUser = authResult.additionalUserInfo?.isNewUser ?? false

        if isNewUser, let registrationConsent, registrationConsent.isValid {
            do {
                try await syncUserDocument(
                    for: authResult.user,
                    preferredUsername: preferredUsername,
                    registrationConsent: registrationConsent
                )
            } catch {
                let userDoc = try? await firestore.collection("users").document(authResult.user.uid).getDocument()
                if userDoc?.exists == true {
                    _ = try? await authResult.user.getIDToken(forcingRefresh: true)
                    return
                }
                try? await authResult.user.delete()
                try? auth.signOut()
                throw readableRegistrationBootstrapError(error)
            }
            return
        }

        if isNewUser {
            try? await authResult.user.delete()
            try? auth.signOut()
            throw NSError(
                domain: "FirebaseAuthService",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "Bitte nutze den Registrieren-Flow und bestätige AGB sowie Datenschutz."]
            )
        }

        await syncUserDocumentIfPossible(for: authResult.user, preferredUsername: preferredUsername)
    }

    func register(
        username: String,
        email: String,
        whatsApp: String,
        password: String,
        registrationConsent: RegistrationLegalConsent
    ) async throws {
        guard registrationConsent.isValid else {
            throw NSError(
                domain: "FirebaseAuthService",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "Bitte akzeptiere AGB und Datenschutz, um fortzufahren."]
            )
        }
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let normalizedUsername = Self.sanitizedUsername(
            username,
            fallbackEmail: normalizedEmail
        )
        let result = try await auth.createUser(withEmail: normalizedEmail, password: password)
        await syncSessionClaimsIfPossible(for: result.user)

        let changeRequest = result.user.createProfileChangeRequest()
        changeRequest.displayName = normalizedUsername
        try await changeRequest.commitChanges()

        do {
            try await bootstrapRegisteredUserViaServer(
                for: result.user,
                username: normalizedUsername,
                whatsApp: whatsApp.trimmedNilIfEmpty,
                registrationConsent: registrationConsent
            )
            _ = try await result.user.getIDToken(forcingRefresh: true)
        } catch {
            let userDoc = try? await firestore.collection("users").document(result.user.uid).getDocument()
            if userDoc?.exists == true {
                _ = try? await result.user.getIDToken(forcingRefresh: true)
                return
            }
            try? await result.user.delete()
            throw readableRegistrationBootstrapError(error)
        }
    }

    func updateCurrentProfile(
        username: String,
        whatsApp: String?,
        profileTagline: String?,
        profileBio: String?,
        instagramHandle: String?
    ) async throws -> User {
        guard let authUser = auth.currentUser else {
            throw NSError(
                domain: "FirebaseAuthService",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: "Kein Benutzer angemeldet."]
            )
        }

        let normalizedEmail = authUser.email?.trimmedNilIfEmpty?.lowercased() ?? ""
        let normalizedUsername = Self.sanitizedUsername(
            username,
            authUserDisplayName: authUser.displayName,
            fallbackEmail: normalizedEmail
        )
        if normalizedUsername.count > 32 {
            throw NSError(
                domain: "FirebaseAuthService",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "Der Benutzername darf maximal 32 Zeichen lang sein."]
            )
        }
        let normalizedWhatsApp = whatsApp?.trimmedNilIfEmpty
        let normalizedTagline = profileTagline?.trimmedNilIfEmpty
        let normalizedBio = profileBio?.trimmedNilIfEmpty
        let normalizedInstagramHandle = instagramHandle?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "@", with: "")
            .trimmedNilIfEmpty
        if let normalizedTagline, normalizedTagline.count > 60 {
            throw NSError(
                domain: "FirebaseAuthService",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "Die Kurzinfo darf maximal 60 Zeichen lang sein."]
            )
        }
        if let normalizedBio, normalizedBio.count > 240 {
            throw NSError(
                domain: "FirebaseAuthService",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "Die Bio darf maximal 240 Zeichen lang sein."]
            )
        }
        if let normalizedInstagramHandle, normalizedInstagramHandle.count > 40 {
            throw NSError(
                domain: "FirebaseAuthService",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "Der Instagram-Handle ist zu lang."]
            )
        }

        let changeRequest = authUser.createProfileChangeRequest()
        changeRequest.displayName = normalizedUsername
        try await changeRequest.commitChanges()

        let payload: [String: Any] = [
            "username": normalizedUsername,
            "whatsApp": normalizedWhatsApp ?? NSNull(),
            "profileTagline": normalizedTagline ?? NSNull(),
            "profileBio": normalizedBio ?? NSNull(),
            "instagramHandle": normalizedInstagramHandle ?? NSNull()
        ]

        try await firestore.collection("users").document(authUser.uid).setData(payload, merge: true)
        let currentSnapshot = try await firestore.collection("users").document(authUser.uid).getDocument()
        try await syncPublicProfileDocument(
            uid: authUser.uid,
            username: normalizedUsername,
            profileImageURL: (currentSnapshot.data()?["profileImageURL"] as? String)?.trimmedNilIfEmpty,
            profileImagePath: (currentSnapshot.data()?["profileImagePath"] as? String)?.trimmedNilIfEmpty,
            profileTagline: normalizedTagline,
            profileBio: normalizedBio,
            instagramHandle: normalizedInstagramHandle,
            whatsApp: normalizedWhatsApp
        )
        try await refreshAuthToken(for: authUser)
        return try await fetchUser(uid: authUser.uid) ?? authUser.toAppUser()
    }

    func updateCurrentAIAccessEnabled(_ enabled: Bool) async throws -> User {
        guard let authUser = auth.currentUser else {
            throw NSError(
                domain: "FirebaseAuthService",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: "Kein Benutzer angemeldet."]
            )
        }

        try await firestore.collection("users").document(authUser.uid).setData([
            "aiAccessEnabled": enabled,
            "aiConsentGiven": enabled,
            "aiConsentUpdatedAt": Timestamp(date: .now),
            "aiConsentSource": "ios_settings"
        ], merge: true)

        try await refreshAuthToken(for: authUser)
        return try await fetchUser(uid: authUser.uid) ?? authUser.toAppUser()
    }

    func signOut() throws {
        GIDSignIn.sharedInstance.signOut()
        try auth.signOut()
    }

    func deleteCurrentAccount() async throws {
        guard let deletingUID = auth.currentUser?.uid else {
            throw NSError(
                domain: "FirebaseAuthService",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: AppLocalized.text("auth.delete.sign_in", fallback: "Sign in before deleting your account.")]
            )
        }

        do {
            let response = try await callCloudFunction("deleteCurrentUserAccount")
            guard let data = response.data as? [String: Any], data["deleted"] as? Bool == true else {
                throw NSError(domain: "AccountDeletionReceipt", code: 1, userInfo: [
                    NSLocalizedDescriptionKey: AppLocalized.text("auth.delete.unconfirmed", fallback: "Account deletion has not been confirmed. Check with support before trying again.")
                ])
            }
        } catch {
            throw readableAccountDeletionError(error)
        }

        let directCleanup = Result { try KeychainDirectOrderJournal.removeDeletedOwner(deletingUID) }
        NotificationCenter.default.post(name: .skydownAccountDeletionConfirmed, object: deletingUID)
        // Never sign out a different account that became active during the request.
        if auth.currentUser?.uid == deletingUID {
            GIDSignIn.sharedInstance.signOut()
            try? auth.signOut()
        }
        try directCleanup.get()
    }

    func fetchCurrentUser() async throws -> User? {
        guard let currentAuthUser = auth.currentUser else {
            return nil
        }
        return await currentSessionUser(for: currentAuthUser)
    }

    private func fetchUser(uid: String, snapshot reused: DocumentSnapshot? = nil) async throws -> User? {
        let snapshot: DocumentSnapshot
        if let reused, reused.documentID == uid { snapshot = reused }
        else { snapshot = try await firestore.collection("users").document(uid).getDocument() }
        let authUser = auth.currentUser
        guard snapshot.exists else {
            if let authUser, authUser.uid == uid {
                _ = try? await syncUserDocument(for: authUser)
                return authUser.toAppUser()
            }

            return nil
        }

        let data = snapshot.data() ?? [:]

        let email = (data["email"] as? String)?.trimmedNilIfEmpty
            ?? authUser?.email?.trimmedNilIfEmpty
            ?? ""
        let username = Self.sanitizedUsername(
            data["username"] as? String,
            authUserDisplayName: authUser?.displayName,
            fallbackEmail: email
        )
        let whatsApp = data["whatsApp"] as? String
        let storedIsAdmin = data["isAdmin"] as? Bool ?? false
        let resolvedRole = UserRole.resolve(
            from: data["role"] as? String,
            isAdmin: storedIsAdmin,
            email: email
        )
        let isAdmin = resolvedRole.hasStaffAccess
        let aiAccessEnabled = data["aiAccessEnabled"] as? Bool ?? (resolvedRole == .owner)
        let aiConsentGiven = data["aiConsentGiven"] as? Bool ?? (resolvedRole == .owner)
        let resolvedQuotaPlan = UserQuotaPlan.resolve(
            from: data["quotaPlan"] as? String,
            role: resolvedRole
        )
        let aiTextRequestsPerDay = (data["aiTextRequestsPerDay"] as? NSNumber)?.intValue
            ?? resolvedQuotaPlan.aiTextRequestsPerDay
        let aiVisualRequestsPerDay = (data["aiVisualRequestsPerDay"] as? NSNumber)?.intValue
            ?? resolvedQuotaPlan.aiVisualRequestsPerDay
        let aiAgentRequestsPerDay = (data["aiAgentRequestsPerDay"] as? NSNumber)?.intValue
            ?? resolvedQuotaPlan.aiAgentRequestsPerDay
        let aiHistoryRetentionDays = (data["aiHistoryRetentionDays"] as? NSNumber)?.intValue
            ?? resolvedQuotaPlan.aiHistoryRetentionDays
        let aiSubscriptionCurrentPeriodEndEpochSeconds =
            (data["aiSubscriptionCurrentPeriodEndEpochSeconds"] as? NSNumber)?.intValue
        let aiSubscriptionCheckoutExpiresAtEpochSeconds =
            (data["aiSubscriptionCheckoutExpiresAtEpochSeconds"] as? NSNumber)?.intValue

        let registrationDate = User.registrationDate(
            from: data,
            fallback: authUser?.metadata.creationDate
        )

        return User(
            id: snapshot.documentID,
            email: email,
            username: username,
            profileImageURL: (data["profileImageURL"] as? String)?.trimmedNilIfEmpty,
            whatsApp: whatsApp?.trimmedNilIfEmpty,
            profileTagline: (data["profileTagline"] as? String)?.trimmedNilIfEmpty,
            profileBio: (data["profileBio"] as? String)?.trimmedNilIfEmpty,
            instagramHandle: (data["instagramHandle"] as? String)?.trimmedNilIfEmpty,
            registrationDate: registrationDate,
            isAdmin: isAdmin,
            role: resolvedRole.rawValue,
            quotaPlan: resolvedQuotaPlan.rawValue,
            aiAccessEnabled: aiAccessEnabled,
            aiConsentGiven: aiConsentGiven,
            aiTextRequestsPerDay: aiTextRequestsPerDay,
            aiVisualRequestsPerDay: aiVisualRequestsPerDay,
            aiAgentRequestsPerDay: aiAgentRequestsPerDay,
            aiHistoryRetentionDays: aiHistoryRetentionDays,
            aiSubscriptionStatus: (data["aiSubscriptionStatus"] as? String)?.trimmedNilIfEmpty,
            aiSubscriptionPlan: (data["aiSubscriptionPlan"] as? String)?.trimmedNilIfEmpty,
            aiSubscriptionCurrentPeriodEndEpochSeconds: aiSubscriptionCurrentPeriodEndEpochSeconds,
            aiSubscriptionCheckoutExpiresAtEpochSeconds: aiSubscriptionCheckoutExpiresAtEpochSeconds,
            aiSubscriptionCancelAtPeriodEnd: data["aiSubscriptionCancelAtPeriodEnd"] as? Bool ?? false,
            aiSubscriptionProvider: (data["aiSubscriptionProvider"] as? String)?.trimmedNilIfEmpty,
            aiSubscriptionSourcePlatform: (data["aiSubscriptionSourcePlatform"] as? String)?.trimmedNilIfEmpty,
            aiSubscriptionProductID: (data["aiSubscriptionProductId"] as? String)?.trimmedNilIfEmpty,
            canManageMusicCatalog: (data["canManageMusicCatalog"] as? Bool) ?? (resolvedRole == .owner),
            canManageVideoCatalog: (data["canManageVideoCatalog"] as? Bool) ?? (resolvedRole == .owner),
            canModerateProfiles: (data["canModerateProfiles"] as? Bool) ?? (resolvedRole == .owner)
        )
    }

    @discardableResult
    private func syncUserDocument(
        for authUser: FirebaseAuth.User,
        preferredUsername: String? = nil,
        registrationConsent: RegistrationLegalConsent? = nil
    ) async throws -> DocumentSnapshot? {
        let documentReference = firestore.collection("users").document(authUser.uid)
        let snapshot = try await documentReference.getDocument()
        let email = authUser.email?.trimmedNilIfEmpty?.lowercased() ?? ""
        let username = Self.sanitizedUsername(
            preferredUsername,
            authUserDisplayName: authUser.displayName,
            fallbackEmail: email
        )
        let bootstrapRole = UserRole.resolve(from: nil, isAdmin: false, email: email)

        guard snapshot.exists else {
            try await ensureRegistrationAllowedForBootstrap(authUser: authUser, bootstrapRole: bootstrapRole)
            let effectiveConsent = registrationConsent ?? .legacy(
                aiConsentEnabled: bootstrapRole == .owner,
                source: "ios_legacy_sync"
            )
            do {
                try await bootstrapRegisteredUserViaServer(
                    for: authUser,
                    username: username,
                    whatsApp: nil,
                    registrationConsent: effectiveConsent
                )
                _ = try await authUser.getIDToken(forcingRefresh: true)
                return nil
            } catch {
                try await bootstrapRegisteredUserViaClient(
                    for: authUser,
                    username: username,
                    whatsApp: nil,
                    registrationConsent: effectiveConsent
                )
                _ = try await authUser.getIDToken(forcingRefresh: true)
                return nil
            }
        }

        let data = snapshot.data() ?? [:]
        var repairFields: [String: Any] = [:]

        if (data["username"] as? String)?.trimmedNilIfEmpty == nil {
            repairFields["username"] = username
        }

        let storedIsAdmin = data["isAdmin"] as? Bool ?? false
        let resolvedRole = UserRole.resolve(
            from: data["role"] as? String,
            isAdmin: storedIsAdmin,
            email: email
        )

        // Owner values are enforced, but only written when the stored value differs (no write per refresh).
        let isOwner = resolvedRole == .owner
        if (data["role"] as? String)?.trimmedNilIfEmpty == nil || (isOwner && data["role"] as? String != resolvedRole.rawValue) {
            repairFields["role"] = resolvedRole.rawValue
        }

        if (data["email"] as? String)?.trimmedNilIfEmpty?.lowercased() != email {
            repairFields["email"] = email
        }

        if (data["isAdmin"] as? Bool) != resolvedRole.hasStaffAccess {
            repairFields["isAdmin"] = resolvedRole.hasStaffAccess
        }

        let resolvedQuotaPlan = UserQuotaPlan.resolve(
            from: data["quotaPlan"] as? String,
            role: resolvedRole
        )

        if (data["quotaPlan"] as? String)?.trimmedNilIfEmpty != resolvedQuotaPlan.rawValue {
            repairFields["quotaPlan"] = resolvedQuotaPlan.rawValue
        }

        if data["aiAccessEnabled"] == nil {
            repairFields["aiAccessEnabled"] = resolvedRole == .owner
        }

        if data["termsAcceptedAt"] == nil {
            repairFields["termsAcceptedAt"] = Timestamp(date: .now)
        }

        if data["privacyAcceptedAt"] == nil {
            repairFields["privacyAcceptedAt"] = Timestamp(date: .now)
        }

        if (data["termsVersion"] as? String)?.trimmedNilIfEmpty == nil {
            repairFields["termsVersion"] = "legacy"
        }

        if (data["privacyVersion"] as? String)?.trimmedNilIfEmpty == nil {
            repairFields["privacyVersion"] = "legacy"
        }

        if (data["legalConsentSource"] as? String)?.trimmedNilIfEmpty == nil {
            repairFields["legalConsentSource"] = "ios_legacy_sync"
        }

        if data["aiConsentGiven"] == nil {
            repairFields["aiConsentGiven"] = resolvedRole == .owner
        }

        if data["aiConsentUpdatedAt"] == nil {
            repairFields["aiConsentUpdatedAt"] = Timestamp(date: .now)
        }

        if (data["aiConsentSource"] as? String)?.trimmedNilIfEmpty == nil {
            repairFields["aiConsentSource"] = "ios_legacy_sync"
        }

        if let registrationConsent, registrationConsent.isValid {
            repairFields.merge(consentPayload(from: registrationConsent), uniquingKeysWith: { _, new in new })
            repairFields["aiAccessEnabled"] = registrationConsent.aiConsentEnabled
            repairFields["aiConsentGiven"] = registrationConsent.aiConsentEnabled
        }

        let minimumTextRequestsPerDay = resolvedQuotaPlan.aiTextRequestsPerDay
        let currentTextRequestsPerDay = (data["aiTextRequestsPerDay"] as? NSNumber)?.intValue
        if currentTextRequestsPerDay == nil ||
            currentTextRequestsPerDay.map({ $0 < minimumTextRequestsPerDay }) == true ||
            (isOwner && currentTextRequestsPerDay != resolvedQuotaPlan.aiTextRequestsPerDay) {
            repairFields["aiTextRequestsPerDay"] = resolvedQuotaPlan.aiTextRequestsPerDay
        }

        let minimumVisualRequestsPerDay = resolvedQuotaPlan.aiVisualRequestsPerDay
        let currentVisualRequestsPerDay = (data["aiVisualRequestsPerDay"] as? NSNumber)?.intValue
        if currentVisualRequestsPerDay == nil ||
            currentVisualRequestsPerDay.map({ $0 < minimumVisualRequestsPerDay }) == true ||
            (isOwner && currentVisualRequestsPerDay != resolvedQuotaPlan.aiVisualRequestsPerDay) {
            repairFields["aiVisualRequestsPerDay"] = resolvedQuotaPlan.aiVisualRequestsPerDay
        }

        let minimumAgentRequestsPerDay = resolvedQuotaPlan.aiAgentRequestsPerDay
        let currentAgentRequestsPerDay = (data["aiAgentRequestsPerDay"] as? NSNumber)?.intValue
        if currentAgentRequestsPerDay == nil ||
            currentAgentRequestsPerDay.map({ $0 < minimumAgentRequestsPerDay }) == true ||
            (isOwner && currentAgentRequestsPerDay != resolvedQuotaPlan.aiAgentRequestsPerDay) {
            repairFields["aiAgentRequestsPerDay"] = resolvedQuotaPlan.aiAgentRequestsPerDay
        }

        let minimumHistoryRetentionDays = resolvedQuotaPlan.aiHistoryRetentionDays
        let currentHistoryRetentionDays = (data["aiHistoryRetentionDays"] as? NSNumber)?.intValue
        let allowedHistoryRetentionDays = [1, 3, 7, 30]
        if currentHistoryRetentionDays == nil ||
            currentHistoryRetentionDays.map({ !allowedHistoryRetentionDays.contains($0) || $0 < minimumHistoryRetentionDays }) == true ||
            (isOwner && currentHistoryRetentionDays != resolvedQuotaPlan.aiHistoryRetentionDays) {
            repairFields["aiHistoryRetentionDays"] = resolvedQuotaPlan.aiHistoryRetentionDays
        }

        if data["canManageMusicCatalog"] == nil || (isOwner && data["canManageMusicCatalog"] as? Bool != true) {
            repairFields["canManageMusicCatalog"] = resolvedRole == .owner
        }

        if data["canManageVideoCatalog"] == nil || (isOwner && data["canManageVideoCatalog"] as? Bool != true) {
            repairFields["canManageVideoCatalog"] = resolvedRole == .owner
        }

        if data["canModerateProfiles"] == nil || (isOwner && data["canModerateProfiles"] as? Bool != true) {
            repairFields["canModerateProfiles"] = resolvedRole == .owner
        }

        if !repairFields.isEmpty {
            try await refreshAuthToken(for: authUser)
            try await documentReference.setData(repairFields, merge: true)
        }

        try await syncPublicProfileDocument(
            uid: authUser.uid,
            username: (data["username"] as? String)?.trimmedNilIfEmpty ?? username,
            profileImageURL: (data["profileImageURL"] as? String)?.trimmedNilIfEmpty,
            profileImagePath: (data["profileImagePath"] as? String)?.trimmedNilIfEmpty,
            profileTagline: (data["profileTagline"] as? String)?.trimmedNilIfEmpty,
            profileBio: (data["profileBio"] as? String)?.trimmedNilIfEmpty,
            instagramHandle: (data["instagramHandle"] as? String)?.trimmedNilIfEmpty,
            whatsApp: (data["whatsApp"] as? String)?.trimmedNilIfEmpty
        )
        scheduleSessionClaimsSyncIfNeeded(for: authUser)
        // Unchanged document: the caller can map this snapshot instead of reading it again.
        return repairFields.isEmpty ? snapshot : nil
    }

    private func currentSessionUser(for firebaseUser: FirebaseAuth.User) async -> User {
        do {
            let unchanged = try await syncUserDocument(for: firebaseUser)
            return try await fetchUser(uid: firebaseUser.uid, snapshot: unchanged) ?? firebaseUser.toAppUser()
        } catch {
            return firebaseUser.toAppUser()
        }
    }

    private func startCurrentUserAccessObservation(
        for authUser: FirebaseAuth.User,
        baseline: String?,
        onChange: @escaping @MainActor (User?) -> Void
    ) {
        resetCurrentUserAccessObservation()
        currentUserAccessFingerprint = baseline
        let observedUID = authUser.uid

        currentUserAccessListener = firestore.collection("users").document(observedUID).addSnapshotListener { [weak self] snapshot, error in
            guard let self else { return }
            guard error == nil else { return }
            guard let nextFingerprint = self.sessionAccessFingerprint(from: snapshot) else { return }
            guard nextFingerprint != self.currentUserAccessFingerprint else { return }

            self.currentUserAccessFingerprint = nextFingerprint

            Task {
                guard let currentAuthUser = self.auth.currentUser, currentAuthUser.uid == observedUID else { return }
                try? await self.refreshAuthToken(for: currentAuthUser)
                let refreshedUser = await self.currentSessionUser(for: currentAuthUser)
                await onChange(refreshedUser)
            }
        }
    }

    private func resetCurrentUserAccessObservation() {
        currentUserAccessListener?.remove()
        currentUserAccessListener = nil
        currentUserAccessFingerprint = nil
    }

    private func sessionAccessFingerprint(for user: User?) -> String? {
        guard let user else { return nil }
        let userID = user.id?.trimmedNilIfEmpty ?? auth.currentUser?.uid
        guard let userID else { return nil }

        return [
            userID,
            user.role.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
            String(user.isAdmin),
            String(user.aiAccessEnabled),
            String(user.aiConsentGiven),
            String(user.canManageMusicCatalog),
            String(user.canManageVideoCatalog),
            String(user.canModerateProfiles)
        ].joined(separator: "|")
    }

    private func sessionAccessFingerprint(from snapshot: DocumentSnapshot?) -> String? {
        guard let snapshot, snapshot.exists else { return nil }
        let data = snapshot.data() ?? [:]

        return [
            snapshot.documentID,
            ((data["role"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()) ?? "",
            String((data["isAdmin"] as? Bool) == true),
            String((data["aiAccessEnabled"] as? Bool) == true),
            String((data["aiConsentGiven"] as? Bool) == true),
            String((data["canManageMusicCatalog"] as? Bool) == true),
            String((data["canManageVideoCatalog"] as? Bool) == true),
            String((data["canModerateProfiles"] as? Bool) == true)
        ].joined(separator: "|")
    }

    private func refreshAuthToken(for authUser: FirebaseAuth.User) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            let resumeGate = ContinuationResumeGate()

            authUser.getIDTokenForcingRefresh(true) { _, error in
                if let error {
                    resumeGate.resume {
                        continuation.resume(throwing: error)
                    }
                } else {
                    resumeGate.resume {
                        continuation.resume(returning: ())
                    }
                }
            }
        }
    }

    private func syncSessionClaims(for authUser: FirebaseAuth.User) async throws {
        do {
            _ = try await callCloudFunction("syncCurrentUserClaims")
            try await refreshAuthToken(for: authUser)
        } catch {
            let nsError = error as NSError
            let functionsCode = FunctionsErrorCode(rawValue: nsError.code)
            if nsError.domain == FunctionsErrorDomain,
               functionsCode == .notFound || functionsCode == .unimplemented {
                return
            }
            throw error
        }
    }

    private func callCloudFunction(
        _ functionName: String,
        payload: Any = [:]
    ) async throws -> HTTPSCallableResult {
        try await functions.invokeCallable(functionName, payload: payload)
    }

    private func syncSessionClaimsIfPossible(for authUser: FirebaseAuth.User) async {
        do {
            try await syncSessionClaims(for: authUser)
        } catch {
            skydownDebugLog("Dev Hinweis: Session Claims konnten nicht synchronisiert werden: \(error.localizedDescription)")
        }
    }

    private func scheduleSessionClaimsSyncIfNeeded(for authUser: FirebaseAuth.User) {
        let cacheKey = Self.claimsSyncTimestampKeyPrefix + authUser.uid
        let now = Date().timeIntervalSince1970
        let lastAttempt = UserDefaults.standard.double(forKey: cacheKey)
        guard now - lastAttempt >= Self.claimsSyncCooldown else { return }
        UserDefaults.standard.set(now, forKey: cacheKey)

        let expectedUID = authUser.uid
        Task { [weak self] in
            guard let self else { return }
            guard let currentUser = self.auth.currentUser, currentUser.uid == expectedUID else { return }
            await self.syncSessionClaimsIfPossible(for: currentUser)
        }
    }

    private func readableAccountDeletionError(_ error: Error) -> Error {
        let nsError = error as NSError

        if nsError.domain == FunctionsErrorDomain,
           let functionsCode = FunctionsErrorCode(rawValue: nsError.code) {
            let message: String
            switch functionsCode {
            case .failedPrecondition, .aborted:
                let details = nsError.userInfo[FunctionsErrorDetailsKey] as? [String: Any]
                switch details?["reason"] as? String {
                case "account_deletion_requires_order_review":
                    message = AppLocalized.text("auth.delete.order_review", fallback: "Automatic deletion was stopped to protect order and financial records. Contact support for a reviewed account deletion.")
                case "account_deletion_requires_subscription_review":
                    message = AppLocalized.text("auth.delete.subscription_review", fallback: "Subscription and payment references need review before account deletion. Deleting your account does not cancel a subscription. Contact support.")
                case "account_deletion_in_progress":
                    message = AppLocalized.text("auth.delete.in_progress", fallback: "Account deletion is already in progress. Please wait; new orders are blocked.")
                case "account_deletion_cleanup_incomplete", "account_deletion_state_review":
                    message = AppLocalized.text("auth.delete.incomplete", fallback: "Account deletion could not be completed. Some data may already have been removed. New orders remain blocked. Contact support.")
                default:
                    message = functionsCode == .aborted
                        ? AppLocalized.text("auth.delete.status_unclear", fallback: "The account deletion status is unclear. Check with support before trying again.")
                        : AppLocalized.text("auth.delete.reauth", fallback: "Sign in again before deleting your account.")
                }
            case .unauthenticated:
                message = AppLocalized.text("auth.delete.sign_in", fallback: "Sign in before deleting your account.")
            case .notFound, .unimplemented:
                message = AppLocalized.text("auth.delete.unavailable", fallback: "Account deletion is currently unavailable.")
            default:
                message = AppLocalized.text("auth.delete.failed", fallback: "Account deletion could not be confirmed. Check with support before trying again.")
            }

            return NSError(
                domain: "FirebaseAuthService",
                code: nsError.code,
                userInfo: [NSLocalizedDescriptionKey: message]
            )
        }

        if let authCode = AuthErrorCode(rawValue: nsError.code),
           authCode == .requiresRecentLogin {
            return NSError(
                domain: "FirebaseAuthService",
                code: nsError.code,
                userInfo: [NSLocalizedDescriptionKey: AppLocalized.text("auth.delete.reauth", fallback: "Sign in again before deleting your account.")]
            )
        }

        return error
    }

    private func syncUserDocumentIfPossible(
        for authUser: FirebaseAuth.User,
        preferredUsername: String? = nil,
        registrationConsent: RegistrationLegalConsent? = nil
    ) async {
        do {
            try await syncUserDocument(
                for: authUser,
                preferredUsername: preferredUsername,
                registrationConsent: registrationConsent
            )
        } catch {
            skydownDebugLog("Dev Hinweis: Benutzerdokument konnte nicht synchronisiert werden: \(error.localizedDescription)")
        }
    }

    private func ensureRegistrationsOpen() async throws {
        let snapshot = try await firestore.collection("system").document("runtimeConfig").getDocument()
        let data = snapshot.data() ?? [:]
        let registrationsEnabled = (data["registrationsEnabled"] as? Bool) ?? true
        let lockdown = (data["lockdown"] as? Bool) ?? false

        if !registrationsEnabled || lockdown {
            throw NSError(
                domain: "FirebaseAuthService",
                code: 423,
                userInfo: [NSLocalizedDescriptionKey: "Registrierungen sind derzeit pausiert."]
            )
        }
    }

    private func ensureRegistrationAllowedForBootstrap(
        authUser: FirebaseAuth.User,
        bootstrapRole: UserRole
    ) async throws {
        guard bootstrapRole != .owner else { return }

        do {
            try await ensureRegistrationsOpen()
        } catch {
            try? await authUser.delete()
            throw error
        }
    }

    private func syncPublicProfileDocument(
        uid: String,
        username: String,
        profileImageURL: String?,
        profileImagePath: String?,
        profileTagline: String?,
        profileBio: String?,
        instagramHandle: String?,
        whatsApp: String?
    ) async throws {
        let documentReference = firestore.collection("userProfiles").document(uid)
        let snapshot = try await documentReference.getDocument()
        let stored = snapshot.data() ?? [:]
        func same(_ key: String, _ value: String?) -> Bool {
            ((stored[key] as? String)?.trimmedNilIfEmpty) == value?.trimmedNilIfEmpty
        }
        // Skip the write when the public profile already matches (it used to be rewritten on every refresh).
        if snapshot.exists, stored["createdAt"] is Timestamp, same("ownerUid", uid), same("username", username),
           same("profileImageURL", profileImageURL), same("profileImagePath", profileImagePath),
           same("profileTagline", profileTagline), same("profileBio", profileBio),
           same("instagramHandle", instagramHandle), same("whatsApp", whatsApp) {
            return
        }
        let createdAt = (stored["createdAt"] as? Timestamp) ?? Timestamp(date: .now)
        var payload: [String: Any] = [
            "ownerUid": uid,
            "username": username,
            "createdAt": createdAt,
            "updatedAt": Timestamp(date: .now)
        ]

        payload["profileImageURL"] = profileImageURL ?? NSNull()
        payload["profileImagePath"] = profileImagePath ?? NSNull()
        payload["profileTagline"] = profileTagline ?? NSNull()
        payload["profileBio"] = profileBio ?? NSNull()
        payload["instagramHandle"] = instagramHandle ?? NSNull()
        payload["whatsApp"] = whatsApp ?? NSNull()

        do {
            try await documentReference.setData(payload, merge: true)
        } catch {
            let nsError = error as NSError
            if nsError.domain == FirestoreErrorDomain,
               nsError.code == FirestoreErrorCode.permissionDenied.rawValue {
                return
            }

            throw error
        }
    }

    private func bootstrapRegisteredUserViaServer(
        for authUser: FirebaseAuth.User,
        username: String,
        whatsApp: String?,
        registrationConsent: RegistrationLegalConsent
    ) async throws {
        _ = try await callCloudFunction(
            "bootstrapRegisteredUser",
            payload: [
                "username": username,
                "whatsApp": whatsApp ?? "",
                "registrationConsent": [
                    "acceptedTerms": registrationConsent.acceptedTerms,
                    "acceptedPrivacyPolicy": registrationConsent.acceptedPrivacyPolicy,
                    "aiConsentEnabled": registrationConsent.aiConsentEnabled,
                    "legalVersionLabel": registrationConsent.normalizedLegalVersionLabel,
                    "consentSource": registrationConsent.normalizedConsentSource,
                ],
            ]
        )
    }

    private func bootstrapRegisteredUserViaClient(
        for authUser: FirebaseAuth.User,
        username: String,
        whatsApp: String?,
        registrationConsent: RegistrationLegalConsent
    ) async throws {
        let documentReference = firestore.collection("users").document(authUser.uid)
        let existingSnapshot = try? await documentReference.getDocument()
        if existingSnapshot?.exists == true {
            return
        }

        let providerEmail = authUser.providerData
            .compactMap { $0.email?.trimmedNilIfEmpty?.lowercased() }
            .first
        let normalizedEmail = authUser.email?.trimmedNilIfEmpty?.lowercased()
            ?? providerEmail
            ?? "apple-\(String(authUser.uid.prefix(12)).lowercased())@privaterelay.appleid.com"
        let resolvedRole = UserRole.resolve(from: nil, isAdmin: false, email: normalizedEmail)
        let quotaPlan = UserQuotaPlan.defaultPlan(for: resolvedRole)
        let isOwner = resolvedRole == .owner
        let aiConsentEnabled = isOwner || registrationConsent.aiConsentEnabled
        let now = Timestamp(date: .now)
        let normalizedWhatsApp = whatsApp?.trimmedNilIfEmpty
        let whatsAppValue: Any = normalizedWhatsApp.map { $0 as Any } ?? NSNull()

        let payload: [String: Any] = [
            "email": normalizedEmail,
            "username": username,
            "profileImageURL": NSNull(),
            "profileImagePath": NSNull(),
            "whatsApp": whatsAppValue,
            "profileTagline": NSNull(),
            "profileBio": NSNull(),
            "instagramHandle": NSNull(),
            "registrationDateEpochMillis": Int(Date().timeIntervalSince1970 * 1000),
            "isAdmin": isOwner,
            "role": resolvedRole.rawValue,
            "quotaPlan": quotaPlan.rawValue,
            "aiAccessEnabled": aiConsentEnabled,
            "termsAcceptedAt": now,
            "privacyAcceptedAt": now,
            "termsVersion": registrationConsent.normalizedLegalVersionLabel,
            "privacyVersion": registrationConsent.normalizedLegalVersionLabel,
            "legalConsentSource": registrationConsent.normalizedConsentSource,
            "aiConsentGiven": aiConsentEnabled,
            "aiConsentUpdatedAt": now,
            "aiConsentSource": registrationConsent.normalizedConsentSource,
            "aiTextRequestsPerDay": quotaPlan.aiTextRequestsPerDay,
            "aiVisualRequestsPerDay": quotaPlan.aiVisualRequestsPerDay,
            "aiAgentRequestsPerDay": quotaPlan.aiAgentRequestsPerDay,
            "aiHistoryRetentionDays": quotaPlan.aiHistoryRetentionDays,
            "canManageMusicCatalog": isOwner,
            "canManageVideoCatalog": isOwner,
            "canModerateProfiles": isOwner
        ]

        try await documentReference.setData(payload, merge: false)

        try await syncPublicProfileDocument(
            uid: authUser.uid,
            username: username,
            profileImageURL: nil,
            profileImagePath: nil,
            profileTagline: nil,
            profileBio: nil,
            instagramHandle: nil,
            whatsApp: normalizedWhatsApp
        )
    }

    private func readableRegistrationBootstrapError(_ error: Error) -> Error {
        let nsError = error as NSError
        if nsError.domain == FunctionsErrorDomain,
           let functionsCode = FunctionsErrorCode(rawValue: nsError.code) {
            switch functionsCode {
            case .failedPrecondition:
                return NSError(
                    domain: "FirebaseAuthService",
                    code: nsError.code,
                    userInfo: [NSLocalizedDescriptionKey: nsError.localizedDescription]
                )
            case .unauthenticated:
                return NSError(
                    domain: "FirebaseAuthService",
                    code: nsError.code,
                    userInfo: [NSLocalizedDescriptionKey: "Bitte melde dich nach der Registrierung erneut an."]
                )
            default:
                break
            }
        }

        return NSError(
            domain: "FirebaseAuthService",
            code: 500,
            userInfo: [
                NSLocalizedDescriptionKey:
                    "Konto konnte nicht vollständig eingerichtet werden. Bitte versuche es erneut oder nutze eine andere E-Mail."
            ]
        )
    }

    private func consentPayload(from consent: RegistrationLegalConsent) -> [String: Any] {
        let now = Timestamp(date: .now)
        let version = consent.normalizedLegalVersionLabel
        let source = consent.normalizedConsentSource
        return [
            "termsAcceptedAt": now,
            "privacyAcceptedAt": now,
            "termsVersion": version,
            "privacyVersion": version,
            "legalConsentSource": source,
            "aiConsentGiven": consent.aiConsentEnabled,
            "aiConsentUpdatedAt": now,
            "aiConsentSource": source
        ]
    }

    static func sanitizedUsername(
        _ username: String?,
        authUserDisplayName: String? = nil,
        fallbackEmail: String
    ) -> String {
        let candidate = username?.trimmedNilIfEmpty
            ?? authUserDisplayName?.trimmedNilIfEmpty
            ?? fallbackEmail.split(separator: "@").first.map(String.init)?.trimmedNilIfEmpty
            ?? "Skydown User"
        let trimmedCandidate = candidate.trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmedCandidate.count <= 32 {
            return trimmedCandidate
        }

        return String(trimmedCandidate.prefix(32)).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func appleDisplayName(from components: PersonNameComponents?) -> String? {
        guard let components else { return nil }
        let formatter = PersonNameComponentsFormatter()
        formatter.style = .medium
        return formatter.string(from: components).trimmedNilIfEmpty
    }

    private func readableAppleSignInError(_ error: Error) -> Error {
        let nsError = error as NSError
        if nsError.domain == ASAuthorizationError.errorDomain,
           let code = ASAuthorizationError.Code(rawValue: nsError.code),
           code == .canceled {
            return NSError(
                domain: "FirebaseAuthService",
                code: nsError.code,
                userInfo: [NSLocalizedDescriptionKey: "Apple-Anmeldung wurde abgebrochen."]
            )
        }

        return error
    }

    private func topViewController() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .sorted { lhs, rhs in
                rank(for: lhs.activationState) < rank(for: rhs.activationState)
            }

        let candidateWindows = scenes.flatMap { scene in
            scene.windows.sorted { lhs, rhs in
                score(for: lhs) > score(for: rhs)
            }
        }

        for window in candidateWindows {
            if let topController = resolvedTopViewController(from: window.rootViewController) {
                return topController
            }
        }

        return nil
    }

    private func resolvedTopViewController(from root: UIViewController?) -> UIViewController? {
        guard let root else { return nil }

        if let presented = root.presentedViewController {
            return resolvedTopViewController(from: presented)
        }

        if let navigationController = root as? UINavigationController {
            return resolvedTopViewController(from: navigationController.visibleViewController)
        }

        if let tabBarController = root as? UITabBarController {
            return resolvedTopViewController(from: tabBarController.selectedViewController)
        }

        if let splitViewController = root as? UISplitViewController {
            return resolvedTopViewController(from: splitViewController.viewControllers.last)
        }

        return root
    }

    private func rank(for state: UIScene.ActivationState) -> Int {
        switch state {
        case .foregroundActive: return 0
        case .foregroundInactive: return 1
        case .background: return 2
        case .unattached: return 3
        @unknown default: return 4
        }
    }

    private func score(for window: UIWindow) -> Int {
        var value = 0
        if window.isKeyWindow { value += 100 }
        if !window.isHidden { value += 10 }
        if window.alpha > 0 { value += 1 }
        return value
    }
}

private final class AppleSignInCoordinator: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    private let presentationAnchor: ASPresentationAnchor
    private var authorizationController: ASAuthorizationController?
    private var continuation: CheckedContinuation<ASAuthorizationAppleIDCredential, Error>?

    init(presentationAnchor: ASPresentationAnchor) {
        self.presentationAnchor = presentationAnchor
    }

    func signIn(nonce: String) async throws -> ASAuthorizationAppleIDCredential {
        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation

            let provider = ASAuthorizationAppleIDProvider()
            let request = provider.createRequest()
            request.requestedScopes = [.fullName, .email]
            request.nonce = nonce

            let controller = ASAuthorizationController(authorizationRequests: [request])
            authorizationController = controller
            controller.delegate = self
            controller.presentationContextProvider = self
            controller.performRequests()
        }
    }

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        presentationAnchor
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            resume(throwing: AuthServiceError.unsupportedAppleCredential)
            return
        }

        resume(returning: credential)
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        resume(throwing: error)
    }

    private func resume(returning credential: ASAuthorizationAppleIDCredential) {
        continuation?.resume(returning: credential)
        cleanup()
    }

    private func resume(throwing error: Error) {
        continuation?.resume(throwing: error)
        cleanup()
    }

    private func cleanup() {
        continuation = nil
        authorizationController = nil
    }

    nonisolated static func randomNonceString(length: Int = 32) throws -> String {
        precondition(length > 0)

        let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        var remainingLength = length

        while remainingLength > 0 {
            var randomByte: UInt8 = 0
            let status = SecRandomCopyBytes(kSecRandomDefault, 1, &randomByte)
            guard status == errSecSuccess else {
                throw AuthServiceError.appleNonceGenerationFailed
            }

            if randomByte < UInt8(charset.count) {
                result.append(charset[Int(randomByte)])
                remainingLength -= 1
            }
        }

        return result
    }

    nonisolated static func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashedData = SHA256.hash(data: inputData)
        return hashedData.map { String(format: "%02x", $0) }.joined()
    }
}

extension Functions {
    /// Uses the callback-based API to avoid runtime crashes seen with the async wrapper on some iOS builds.
    func invokeCallable(
        _ functionName: String,
        payload: Any = [:]
    ) async throws -> HTTPSCallableResult {
        do {
            return try await invokeCallableOnce(functionName, payload: payload)
        } catch let originalError {
            guard shouldRetryAfterRefreshingAppCheckToken(for: originalError) else {
                throw originalError
            }

            do {
                try await refreshAppCheckToken()
            } catch {
                throw originalError
            }
            return try await invokeCallableOnce(functionName, payload: payload)
        }
    }

    private func invokeCallableOnce(
        _ functionName: String,
        payload: Any = [:]
    ) async throws -> HTTPSCallableResult {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<HTTPSCallableResult, Error>) in
            let resumeGate = ContinuationResumeGate()

            httpsCallable(functionName).call(payload) { result, error in
                if let error {
                    resumeGate.resume {
                        continuation.resume(throwing: error)
                    }
                    return
                }

                guard let result else {
                    resumeGate.resume {
                        continuation.resume(
                            throwing: NSError(
                            domain: "FirebaseFunctions",
                            code: -1,
                            userInfo: [NSLocalizedDescriptionKey: "Cloud Function \(functionName) lieferte kein Ergebnis."]
                        )
                        )
                    }
                    return
                }

                resumeGate.resume {
                    continuation.resume(returning: result)
                }
            }
        }
    }

    private func shouldRetryAfterRefreshingAppCheckToken(for error: Error) -> Bool {
        let nsError = error as NSError
        guard nsError.domain == FunctionsErrorDomain,
              FunctionsErrorCode(rawValue: nsError.code) == .failedPrecondition else {
            return false
        }

        let message = nsError.localizedDescription.lowercased()
        return message.contains("app check") || message.contains("validierung")
    }

    private func refreshAppCheckToken() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            AppCheck.appCheck().token(forcingRefresh: true) { token, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                guard token != nil else {
                    continuation.resume(
                        throwing: NSError(
                            domain: "FirebaseAppCheck",
                            code: -1,
                            userInfo: [NSLocalizedDescriptionKey: "App Check Token konnte nicht aktualisiert werden."]
                        )
                    )
                    return
                }

                continuation.resume(returning: ())
            }
        }
    }
}

private final class ContinuationResumeGate {
    private let lock = NSLock()
    private var hasResumed = false

    func resume(_ block: () -> Void) {
        lock.lock()
        defer { lock.unlock() }

        guard !hasResumed else { return }
        hasResumed = true
        block()
    }
}

private extension FirebaseAuth.User {
    func toAppUser(isAdmin: Bool = false) -> User {
        let fallbackEmail = email?.trimmedNilIfEmpty?.lowercased() ?? ""
        let resolvedRole = UserRole.resolve(from: nil, isAdmin: isAdmin, email: fallbackEmail)
        let quotaPlan = UserQuotaPlan.defaultPlan(for: resolvedRole)
        return User(
            id: uid,
            email: fallbackEmail,
            username: FirebaseAuthService.sanitizedUsername(
                displayName,
                authUserDisplayName: displayName,
                fallbackEmail: fallbackEmail
            ),
            profileImageURL: nil,
            whatsApp: nil,
            profileTagline: nil,
            profileBio: nil,
            instagramHandle: nil,
            registrationDate: metadata.creationDate ?? .now,
            isAdmin: isAdmin,
            role: resolvedRole.rawValue,
            quotaPlan: quotaPlan.rawValue,
            aiAccessEnabled: resolvedRole == .owner,
            aiConsentGiven: resolvedRole == .owner,
            aiTextRequestsPerDay: quotaPlan.aiTextRequestsPerDay,
            aiVisualRequestsPerDay: quotaPlan.aiVisualRequestsPerDay,
            aiAgentRequestsPerDay: quotaPlan.aiAgentRequestsPerDay,
            aiHistoryRetentionDays: quotaPlan.aiHistoryRetentionDays,
            canManageMusicCatalog: resolvedRole == .owner,
            canManageVideoCatalog: resolvedRole == .owner,
            canModerateProfiles: resolvedRole == .owner
        )
    }
}

private extension RegistrationLegalConsent {
    static func legacy(aiConsentEnabled: Bool, source: String) -> RegistrationLegalConsent {
        RegistrationLegalConsent(
            acceptedTerms: true,
            acceptedPrivacyPolicy: true,
            aiConsentEnabled: aiConsentEnabled,
            legalVersionLabel: "legacy",
            consentSource: source
        )
    }
}

private extension String {
    var trimmedNilIfEmpty: String? {
        let value = trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }
}
