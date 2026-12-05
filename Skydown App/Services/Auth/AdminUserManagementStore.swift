import Foundation
import FirebaseFirestore
import FirebaseFunctions
import FirebaseAuth


final class FirestoreAdminUserManagementService: AdminUserManagementServicing {
    private let firestore: Firestore
    private let functions: Functions
    private let collectionName = "users"

    init(
        firestore: Firestore = Firestore.firestore(),
        functions: Functions = Functions.functions(region: "us-central1")
    ) {
        self.firestore = firestore
        self.functions = functions
    }

    func observeUsers(_ onChange: @escaping @MainActor (Result<[User], Error>) -> Void) -> () -> Void {
        let listener = firestore.collection(collectionName).addSnapshotListener { snapshot, error in
            Task { @MainActor in
                if let error {
                    onChange(.failure(error))
                    return
                }

                let users = (snapshot?.documents ?? [])
                    .compactMap(mapManagedUser)
                    .sorted(by: sortUsers)
                onChange(.success(users))
            }
        }

        return {
            listener.remove()
        }
    }

    func updateUser(_ user: User) async throws {
        let revision = await OwnerSessionContext.revision
        let actorUID = Auth.auth().currentUser?.uid
        func validate() async throws {
            guard actorUID != nil, Auth.auth().currentUser?.uid == actorUID,
                  await OwnerSessionContext.revision == revision else { throw CancellationError() }
        }
        try await validate()
        guard let userID = user.id, !userID.isEmpty else {
            throw NSError(
                domain: "AdminUserManagementStore",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "Dieses Konto hat keine gültige Benutzer-ID."]
            )
        }

        do {
            let response = try await functions.invokeCallable("setManagedUserSettings", payload: [
                "uid": userID, "role": user.resolvedRole.rawValue,
                "expectedRevision": user.managedSettingsRevision ?? 0,
                "settings": [
                    "quotaPlan": user.resolvedQuotaPlan.rawValue,
                    "aiAccessEnabled": user.aiAccessEnabled,
                    "aiTextRequestsPerDay": user.aiTextRequestsPerDay,
                    "aiVisualRequestsPerDay": user.aiVisualRequestsPerDay,
                    "aiAgentRequestsPerDay": user.aiAgentRequestsPerDay,
                    "aiHistoryRetentionDays": user.resolvedAIHistoryRetentionDays,
                    "canManageMusicCatalog": user.canManageMusicCatalog,
                    "canManageVideoCatalog": user.canManageVideoCatalog,
                    "canModerateProfiles": user.canModerateProfiles
                ]
            ])
            try await validate()
            guard let data = response.data as? [String: Any], data["uid"] as? String == userID,
                  data["settingsApplied"] as? Bool == true, data["claimsSynced"] as? Bool == true else {
                throw URLError(.cannotParseResponse)
            }
        } catch {
            try await validate()
            if MerchOwnerAccessFailure.isDenied(error) { await OwnerSessionContext.invalidate() }
            throw readableManagedUserUpdateError(error)
        }
    }

    func deleteUser(uid: String) async throws {
        let revision = await OwnerSessionContext.revision
        let actorUID = Auth.auth().currentUser?.uid
        func validate() async throws {
            guard actorUID != nil, Auth.auth().currentUser?.uid == actorUID,
                  await OwnerSessionContext.revision == revision else { throw CancellationError() }
        }
        try await validate()
        do {
            let response = try await functions.invokeCallable("ownerDeleteUserAccount", payload: ["uid": uid])
            try await validate()
            guard let data = response.data as? [String: Any], data["deleted"] as? Bool == true else {
                throw URLError(.cannotParseResponse)
            }
        } catch {
            try await validate()
            if MerchOwnerAccessFailure.isDenied(error) { await OwnerSessionContext.invalidate() }
            throw readableManagedUserDeleteError(error)
        }
    }
}

private func readableManagedUserDeleteError(_ error: Error) -> Error {
    let nsError = error as NSError
    guard nsError.domain == FunctionsErrorDomain, let code = FunctionsErrorCode(rawValue: nsError.code) else { return error }
    let reason = (nsError.userInfo[FunctionsErrorDetailsKey] as? [String: Any])?["reason"] as? String
    let message: String
    switch (code, reason) {
    case (.failedPrecondition, "owner_target"), (.failedPrecondition, "self_target"):
        message = AppLocalized.text("settings.user.delete_account_protected", fallback: "This account is protected and cannot be deleted here.")
    case (.failedPrecondition, _):
        message = AppLocalized.text("settings.user.delete_account_incomplete", fallback: "Deletion was not completed. Accounts with orders stay protected; check the server log.")
    case (.permissionDenied, _):
        message = AppLocalized.text("settings.user.delete_account_owner_only", fallback: "Only the owner can delete accounts. Please sign in again as owner.")
    case (.notFound, _):
        message = AppLocalized.text("settings.user.delete_account_not_deployed", fallback: "Server function not available. Deploy ownerDeleteUserAccount first.")
    default:
        return error
    }
    return NSError(domain: "AdminUserManagementStore", code: code.rawValue, userInfo: [NSLocalizedDescriptionKey: message])
}

private func readableManagedUserUpdateError(_ error: Error) -> Error {
    let nsError = error as NSError
    if nsError.domain == FunctionsErrorDomain,
       let code = FunctionsErrorCode(rawValue: nsError.code) {
        let message: String
        switch code {
        case .notFound:
            message = "Serverfunktion oder Zielkonto nicht verfügbar. Bereitstellung und Konto-ID prüfen; kein Profil löschen oder automatisch neu anlegen."
        case .permissionDenied:
            message = "Rollen dürfen nur vom festen Owner-Konto geändert werden. Bitte als Owner erneut anmelden."
        case .failedPrecondition:
            let details = nsError.userInfo[FunctionsErrorDetailsKey] as? [String: Any]
            message = details?["projectionBlocked"] as? Bool == true
                ? "Rollenabgleich läuft oder sein Ausgang ist unklar. Nicht erneut senden; Ownerdiagnose erforderlich."
                : details?["entitlementChanged"] as? Bool == true
                ? "Rolle synchronisiert, Abo inzwischen beendet. Das Kontingent wurde sicher auf free begrenzt. Bitte Serverstand neu laden."
                : "Abschluss nicht bestätigt. Serverstand neu laden. Bei ausstehender Rollensynchronisierung identische Einstellungen erneut bestätigen; keine andere Rolle setzen."
        case .unauthenticated:
            message = "Bitte neu anmelden und das Konto danach erneut speichern."
        default:
            return error
        }

        return NSError(
            domain: "AdminUserManagementStore",
            code: code.rawValue,
            userInfo: [NSLocalizedDescriptionKey: message]
        )
    }

    if nsError.domain == FirestoreErrorDomain,
       let code = FirestoreErrorCode.Code(rawValue: nsError.code) {
        let message: String
        switch code {
        case .permissionDenied:
            message = "Die neuen Rechte konnten serverseitig nicht gespeichert werden. Bitte die App kurz neu öffnen und den Save erneut ausführen."
        case .unauthenticated:
            message = "Bitte neu anmelden und das Konto danach erneut speichern."
        default:
            return error
        }

        return NSError(
            domain: "AdminUserManagementStore",
            code: nsError.code,
            userInfo: [NSLocalizedDescriptionKey: message]
        )
    }

    return error
}

private func mapManagedUser(document: QueryDocumentSnapshot) -> User? {
    let data = document.data()
    let accountStatus = (data["accountStatus"] as? String)?
        .trimmingCharacters(in: .whitespacesAndNewlines)
        .lowercased()
    let mergedIntoUID = (data["mergedIntoUid"] as? String)?
        .trimmingCharacters(in: .whitespacesAndNewlines)

    if accountStatus == "migrated" || (mergedIntoUID?.isEmpty == false) {
        return nil
    }

    let email = normalizedManagedString(data["email"] as? String) ?? ""
    guard !email.isEmpty else { return nil }

    let username = sanitizedManagedUsername(
        data["username"] as? String,
        fallbackEmail: email
    )
    let storedIsAdmin = data["isAdmin"] as? Bool ?? false
    let resolvedRole = UserRole.resolve(
        from: data["role"] as? String,
        isAdmin: storedIsAdmin,
        email: email
    )
    let resolvedQuotaPlan = UserQuotaPlan.resolve(
        from: data["quotaPlan"] as? String,
        role: resolvedRole
    )
    let isAdmin = resolvedRole.hasStaffAccess
    let registrationDate = User.registrationDate(from: data)

    return User(
        id: document.documentID,
        email: email,
        username: username,
        whatsApp: normalizedManagedString(data["whatsApp"] as? String),
        registrationDate: registrationDate,
        isAdmin: isAdmin,
        role: resolvedRole.rawValue,
        quotaPlan: resolvedQuotaPlan.rawValue,
        aiAccessEnabled: data["aiAccessEnabled"] as? Bool ?? (resolvedRole == .owner),
        aiConsentGiven: data["aiConsentGiven"] as? Bool ?? (resolvedRole == .owner),
        aiTextRequestsPerDay: (data["aiTextRequestsPerDay"] as? NSNumber)?.intValue
            ?? resolvedQuotaPlan.aiTextRequestsPerDay,
        aiVisualRequestsPerDay: (data["aiVisualRequestsPerDay"] as? NSNumber)?.intValue
            ?? resolvedQuotaPlan.aiVisualRequestsPerDay,
        aiAgentRequestsPerDay: (data["aiAgentRequestsPerDay"] as? NSNumber)?.intValue
            ?? resolvedQuotaPlan.aiAgentRequestsPerDay,
        aiHistoryRetentionDays: (data["aiHistoryRetentionDays"] as? NSNumber)?.intValue
            ?? resolvedQuotaPlan.aiHistoryRetentionDays,
        canManageMusicCatalog: (data["canManageMusicCatalog"] as? Bool) ?? (resolvedRole == .owner),
        canManageVideoCatalog: (data["canManageVideoCatalog"] as? Bool) ?? (resolvedRole == .owner),
        canModerateProfiles: (data["canModerateProfiles"] as? Bool) ?? (resolvedRole == .owner),
        managedSettingsRevision: (data["managedSettingsRevision"] as? NSNumber)?.intValue,
        managedRoleSyncStatus: data["managedRoleSyncStatus"] as? String
    )
}


private func sortUsers(lhs: User, rhs: User) -> Bool {
    let leftRoleRank = roleSortRank(lhs.resolvedRole)
    let rightRoleRank = roleSortRank(rhs.resolvedRole)

    if leftRoleRank != rightRoleRank {
        return leftRoleRank < rightRoleRank
    }

    let leftName = lhs.username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    let rightName = rhs.username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    if leftName != rightName {
        return leftName < rightName
    }

    return lhs.email.lowercased() < rhs.email.lowercased()
}

private func sanitizedManagedUsername(_ username: String?, fallbackEmail: String) -> String {
    normalizedManagedString(username)
        ?? normalizedManagedString(fallbackEmail.split(separator: "@").first.map(String.init))
        ?? "Skydown User"
}

private func normalizedManagedString(_ value: String?) -> String? {
    let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return trimmed.isEmpty ? nil : trimmed
}

private func roleSortRank(_ role: UserRole) -> Int {
    switch role {
    case .owner:
        return 0
    case .admin:
        return 1
    case .subadmin:
        return 2
    case .user:
        return 3
    }
}
