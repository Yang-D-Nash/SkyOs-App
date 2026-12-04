package com.nash.skyos.data.repository

import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive

import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.AppTextResolver
import com.nash.skyos.data.GoogleSignInManager
import com.nash.skyos.data.callWithAppCheckRetry
import com.google.firebase.auth.GoogleAuthProvider
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.auth.FirebaseAuthException
import com.google.firebase.auth.FirebaseUser
import com.google.firebase.auth.userProfileChangeRequest
import com.google.firebase.Timestamp
import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.FirebaseFirestoreException
import com.google.firebase.functions.FirebaseFunctionsException
import com.google.firebase.functions.FirebaseFunctions
import com.nash.skyos.R
import com.skydown.shared.model.LoginInput
import com.skydown.shared.model.ProfileUpdateInput
import com.skydown.shared.model.RegistrationConsentInput
import com.skydown.shared.model.RegistrationInput
import com.skydown.shared.model.User
import com.skydown.shared.model.UserQuotaPlan
import com.skydown.shared.model.UserRole
import com.skydown.shared.repository.AuthRepository
import kotlinx.coroutines.tasks.await

class AndroidAuthRepository(
    private val auth: FirebaseAuth = FirebaseAuth.getInstance(),
    private val firestore: FirebaseFirestore = FirebaseFirestore.getInstance(),
    private val functions: FirebaseFunctions = FirebaseFunctions.getInstance("us-central1"),
) : AuthRepository {
    override suspend fun currentUser(): User? {
        val authUser = auth.currentUser ?: return null
        val generation = AppSessionStore.sessionGeneration.value
        val resolved = resolveCurrentUserAfterAuth(authUser)
        currentCoroutineContext().ensureActive()
        if (generation != AppSessionStore.sessionGeneration.value || auth.currentUser?.uid != authUser.uid) {
            throw kotlinx.coroutines.CancellationException("Account session changed")
        }
        // Callers own context-checked publication; this repository read never publishes the session.
        return resolved
    }

    override suspend fun signIn(input: LoginInput): Result<User> {
        return runCatching {
            val authResult = auth.signInWithEmailAndPassword(input.email, input.password).await()
            authResult.user?.let { syncSessionClaimsIfPossible(it, force = true) }
            (authResult.user?.let { resolveCurrentUserAfterAuth(it) }
                ?: error(AppTextResolver.string(R.string.auth_error_user_not_loaded)))
                .also(AppSessionStore::update)
        }.recoverCatching { error ->
            throw error.toReadableAuthError()
        }
    }

    override suspend fun signInWithGoogle(
        idToken: String,
        preferredUsername: String?,
        registrationConsent: RegistrationConsentInput?,
    ): Result<User> {
        return runCatching {
            val credential = GoogleAuthProvider.getCredential(idToken, null)
            val authResult = auth.signInWithCredential(credential).await()
            val firebaseUser = authResult.user ?: error(AppTextResolver.string(R.string.auth_error_google_user_not_loaded))
            val isNewUser = authResult.additionalUserInfo?.isNewUser == true

            if (isNewUser && !registrationConsent.isValidRegistrationConsent()) {
                runCatching { firebaseUser.delete().await() }
                auth.signOut()
                error(AppTextResolver.string(R.string.auth_error_register_flow_required))
            }

            resolveCurrentUserAfterAuth(firebaseUser, preferredUsername, registrationConsent)
                .also(AppSessionStore::update)
        }.recoverCatching { error ->
            throw error.toReadableAuthError()
        }
    }

    override suspend fun register(input: RegistrationInput): Result<User> {
        return runCatching {
            val normalizedEmail = input.email.trim().lowercase()
            val normalizedUsername = sanitizedUsername(
                username = input.username,
                authUserDisplayName = null,
                fallbackEmail = normalizedEmail,
            )
            val authResult = auth.createUserWithEmailAndPassword(input.email, input.password).await()
            val firebaseUser = authResult.user ?: error(AppTextResolver.string(R.string.auth_error_user_not_created))
            firebaseUser.updateProfile(
                userProfileChangeRequest {
                    displayName = normalizedUsername
                },
            ).await()
            val registeredEmail = firebaseUser.email?.takeIf { it.isNotBlank() }?.lowercase() ?: normalizedEmail
            val resolvedRole = UserRole.User
            val quotaPlan = UserQuotaPlan.defaultPlanFor(resolvedRole)
            val user = User(
                id = firebaseUser.uid,
                email = registeredEmail,
                username = normalizedUsername,
                whatsApp = input.whatsApp.ifBlank { null },
                profileTagline = null,
                profileBio = null,
                instagramHandle = null,
                registrationDateEpochMillis = System.currentTimeMillis(),
                isAdmin = false,
                role = resolvedRole.rawValue,
                quotaPlan = quotaPlan.rawValue,
                aiAccessEnabled = input.consent.aiConsentEnabled,
                aiConsentGiven = input.consent.aiConsentEnabled,
                aiTextRequestsPerDay = quotaPlan.aiTextRequestsPerDay,
                aiVisualRequestsPerDay = quotaPlan.aiVisualRequestsPerDay,
                aiAgentRequestsPerDay = quotaPlan.aiAgentRequestsPerDay,
                aiHistoryRetentionDays = quotaPlan.aiHistoryRetentionDays,
                canManageMusicCatalog = false,
                canManageVideoCatalog = false,
                canModerateProfiles = false,
            )
            runCatching {
                bootstrapRegisteredUserViaServer(
                    username = user.username,
                    whatsApp = user.whatsApp,
                    consent = input.consent,
                )
                firebaseUser.getIdToken(true).await()
            }.getOrElse { error ->
                val userDocExists = runCatching {
                    firestore.collection("users").document(firebaseUser.uid).get().await().exists()
                }.getOrDefault(false)
                if (userDocExists) {
                    runCatching { firebaseUser.getIdToken(true).await() }
                } else {
                    runCatching { firebaseUser.delete().await() }
                    throw error.toReadableAuthError()
                }
            }
            val hydratedUser = resolveCurrentUserAfterAuth(
                authUser = firebaseUser,
                preferredUsername = normalizedUsername,
                registrationConsent = input.consent,
            )
            AppSessionStore.update(hydratedUser)
            hydratedUser
        }.recoverCatching { error ->
            throw error.toReadableAuthError()
        }
    }

    override suspend fun signOut(): Result<Unit> {
        return runCatching {
            GoogleSignInManager.client(auth.app.applicationContext).signOut().await()
            auth.signOut()
            AppSessionStore.update(null)
        }
    }

    override suspend fun deleteCurrentAccount(): Result<Unit> {
        return runCatching {
            val deletingUid = checkNotNull(auth.currentUser) { AppTextResolver.string(R.string.auth_error_not_signed_in) }.uid
            val response = functions.getHttpsCallable("deleteCurrentUserAccount").call(emptyMap<String, Any>()).await()
            check((response.data as? Map<*, *>)?.get("deleted") == true) {
                AppTextResolver.string(R.string.auth_delete_unconfirmed)
            }
            val directCleanup = runCatching { com.nash.skyos.data.CheckoutPendingStore.removeDeletedDirectOrder(deletingUid) }
            if (auth.currentUser?.uid == deletingUid) {
                runCatching {
                    GoogleSignInManager.client(auth.app.applicationContext).signOut().await()
                }
                if (auth.currentUser?.uid == deletingUid) {
                    auth.signOut()
                    AppSessionStore.update(null)
                }
            } else if (auth.currentUser == null && AppSessionStore.currentUser.value?.id == deletingUid) {
                AppSessionStore.update(null)
            }
            directCleanup.getOrThrow()
        }.recoverCatching { error ->
            throw error.toReadableAuthError()
        }
    }

    override suspend fun updateCurrentProfile(input: ProfileUpdateInput): Result<User> {
        return runCatching {
            val authUser = auth.currentUser ?: error(AppTextResolver.string(R.string.auth_error_not_signed_in))
            val lease = requireNotNull(AppSessionStore.captureSession(authUser.uid)) { "Anmeldung wird aktualisiert." }
            val documentReference = firestore.collection("users").document(authUser.uid)

            authUser.updateProfile(
                userProfileChangeRequest {
                    displayName = input.username
                },
            ).await()
            check(AppSessionStore.isCurrent(lease) && auth.currentUser?.uid == authUser.uid) { "Konto hat sich geändert." }

            val updates = mutableMapOf<String, Any>(
                "username" to input.username,
                "whatsApp" to (input.whatsApp ?: FieldValue.delete()),
                "profileTagline" to (input.profileTagline ?: FieldValue.delete()),
                "profileBio" to (input.profileBio ?: FieldValue.delete()),
                "instagramHandle" to (input.instagramHandle ?: FieldValue.delete()),
            )

            documentReference.update(updates).await()
            check(AppSessionStore.isCurrent(lease) && auth.currentUser?.uid == authUser.uid) { "Konto hat sich geändert." }
            val currentSnapshot = documentReference.get().await()
            val currentData = currentSnapshot.data.orEmpty()
            syncPublicProfileDocument(
                uid = authUser.uid,
                username = input.username,
                profileImageUrl = currentData["profileImageURL"] as? String,
                profileImagePath = currentData["profileImagePath"] as? String,
                profileTagline = input.profileTagline,
                profileBio = input.profileBio,
                instagramHandle = input.instagramHandle,
                whatsApp = input.whatsApp,
            )
            val updatedUser = syncUserDocument(authUser)
            check(AppSessionStore.isCurrent(lease) && auth.currentUser?.uid == authUser.uid) { "Konto hat sich geändert." }
            AppSessionStore.update(updatedUser)
            updatedUser
        }.recoverCatching { error ->
            throw error.toReadableAuthError()
        }
    }

    override suspend fun updateCurrentAiAccessEnabled(enabled: Boolean): Result<User> {
        return runCatching {
            val authUser = auth.currentUser ?: error(AppTextResolver.string(R.string.auth_error_not_signed_in))
            val lease = requireNotNull(AppSessionStore.captureSession(authUser.uid)) { "Anmeldung wird aktualisiert." }
            val documentReference = firestore.collection("users").document(authUser.uid)
            documentReference.update(
                mapOf(
                    "aiAccessEnabled" to enabled,
                    "aiConsentGiven" to enabled,
                    "aiConsentUpdatedAt" to Timestamp.now(),
                    "aiConsentSource" to "android_settings",
                ),
            ).await()

            val updatedUser = syncUserDocument(authUser)
            check(AppSessionStore.isCurrent(lease) && auth.currentUser?.uid == authUser.uid) { "Konto hat sich geändert." }
            AppSessionStore.update(updatedUser)
            updatedUser
        }.recoverCatching { error ->
            throw error.toReadableAuthError()
        }
    }

    private suspend fun syncUserDocument(
        authUser: FirebaseUser,
        preferredUsername: String? = null,
        registrationConsent: RegistrationConsentInput? = null,
    ): User {
        val documentReference = firestore.collection("users").document(authUser.uid)
        val snapshot = documentReference.get().await()
        val fallbackUser = authUser.toSharedUser()
        val resolvedUsername = resolvedUsername(authUser, preferredUsername)

        if (!snapshot.exists()) {
            val fallbackEmail = authUser.email.orEmpty().lowercase()
            val resolvedRole = UserRole.resolve(
                rawValue = null,
                isAdmin = false,
                email = fallbackEmail,
            )
            ensureRegistrationAllowedForBootstrap(authUser, resolvedRole)
            val effectiveConsent = registrationConsent ?: legacyConsentPayload(
                aiConsentEnabled = resolvedRole == UserRole.Owner,
                source = "android_legacy_sync",
            )
            bootstrapRegisteredUserViaServer(
                username = resolvedUsername,
                whatsApp = null,
                consent = effectiveConsent,
            )
            authUser.getIdToken(true).await()
            return documentReference.get().await().toSharedUser(authUser)
                ?: authUser.toSharedUser().copy(username = resolvedUsername)
        }

        val data = snapshot.data.orEmpty()
        val updates = mutableMapOf<String, Any>()

        if ((data["username"] as? String).isNullOrBlank()) {
            updates["username"] = resolvedUsername
        }

        val hasRegistrationDate = data["registrationDateEpochMillis"] is Number || data["registrationDate"] != null
        if (!hasRegistrationDate) {
            updates["registrationDateEpochMillis"] = authUser.metadata?.creationTimestamp ?: System.currentTimeMillis()
        }

        val storedIsAdmin = data["isAdmin"] as? Boolean ?: false
        val resolvedRole = UserRole.resolve(
            rawValue = data["role"] as? String,
            isAdmin = storedIsAdmin,
            email = data["email"] as? String ?: authUser.email,
        )

        // Owner values are enforced, but only written when the stored value differs (no write per refresh).
        val isOwner = resolvedRole == UserRole.Owner
        if ((data["role"] as? String).isNullOrBlank() || (isOwner && data["role"] != resolvedRole.rawValue)) {
            updates["role"] = resolvedRole.rawValue
        }

        val normalizedEmail = authUser.email.orEmpty().trim().lowercase()
        if ((data["email"] as? String)?.trim()?.lowercase() != normalizedEmail && normalizedEmail.isNotBlank()) {
            updates["email"] = normalizedEmail
        }

        if ((data["isAdmin"] as? Boolean) != resolvedRole.hasStaffAccess) {
            updates["isAdmin"] = resolvedRole.hasStaffAccess
        }

        val quotaPlan = UserQuotaPlan.resolve(
            rawValue = data["quotaPlan"] as? String,
            role = resolvedRole,
        )

        if ((data["quotaPlan"] as? String)?.trim()?.lowercase() != quotaPlan.rawValue) {
            updates["quotaPlan"] = quotaPlan.rawValue
        }

        if (data["aiAccessEnabled"] !is Boolean) {
            updates["aiAccessEnabled"] = resolvedRole == UserRole.Owner
        }

        if (data["termsAcceptedAt"] !is com.google.firebase.Timestamp) {
            updates["termsAcceptedAt"] = Timestamp.now()
        }

        if (data["privacyAcceptedAt"] !is com.google.firebase.Timestamp) {
            updates["privacyAcceptedAt"] = Timestamp.now()
        }

        if ((data["termsVersion"] as? String).isNullOrBlank()) {
            updates["termsVersion"] = "legacy"
        }

        if ((data["privacyVersion"] as? String).isNullOrBlank()) {
            updates["privacyVersion"] = "legacy"
        }

        if ((data["legalConsentSource"] as? String).isNullOrBlank()) {
            updates["legalConsentSource"] = "android_legacy_sync"
        }

        if (data["aiConsentGiven"] !is Boolean) {
            updates["aiConsentGiven"] = resolvedRole == UserRole.Owner
        }

        if (data["aiConsentUpdatedAt"] !is com.google.firebase.Timestamp) {
            updates["aiConsentUpdatedAt"] = Timestamp.now()
        }

        if ((data["aiConsentSource"] as? String).isNullOrBlank()) {
            updates["aiConsentSource"] = "android_legacy_sync"
        }

        registrationConsent
            ?.takeIf { it.isValidRegistrationConsent() }
            ?.let { consent ->
                updates.putAll(consentPayload(consent))
                updates["aiAccessEnabled"] = consent.aiConsentEnabled
                updates["aiConsentGiven"] = consent.aiConsentEnabled
            }

        if (data["aiTextRequestsPerDay"] !is Number || (isOwner && (data["aiTextRequestsPerDay"] as Number).toInt() != quotaPlan.aiTextRequestsPerDay)) {
            updates["aiTextRequestsPerDay"] = quotaPlan.aiTextRequestsPerDay
        }

        if (data["aiVisualRequestsPerDay"] !is Number || (isOwner && (data["aiVisualRequestsPerDay"] as Number).toInt() != quotaPlan.aiVisualRequestsPerDay)) {
            updates["aiVisualRequestsPerDay"] = quotaPlan.aiVisualRequestsPerDay
        }

        if (data["aiAgentRequestsPerDay"] !is Number || (isOwner && (data["aiAgentRequestsPerDay"] as Number).toInt() != quotaPlan.aiAgentRequestsPerDay)) {
            updates["aiAgentRequestsPerDay"] = quotaPlan.aiAgentRequestsPerDay
        }

        if (data["aiHistoryRetentionDays"] !is Number || (isOwner && (data["aiHistoryRetentionDays"] as Number).toInt() != quotaPlan.aiHistoryRetentionDays)) {
            updates["aiHistoryRetentionDays"] = quotaPlan.aiHistoryRetentionDays
        }

        if (data["canManageMusicCatalog"] !is Boolean || (isOwner && data["canManageMusicCatalog"] != true)) {
            updates["canManageMusicCatalog"] = resolvedRole == UserRole.Owner
        }

        if (data["canManageVideoCatalog"] !is Boolean || (isOwner && data["canManageVideoCatalog"] != true)) {
            updates["canManageVideoCatalog"] = resolvedRole == UserRole.Owner
        }

        if (data["canModerateProfiles"] !is Boolean || (isOwner && data["canModerateProfiles"] != true)) {
            updates["canModerateProfiles"] = resolvedRole == UserRole.Owner
        }

        if (updates.isNotEmpty()) {
            documentReference.update(updates).await()
            syncSessionClaimsIfPossible(authUser, force = true)
            syncPublicProfileDocument(
                uid = authUser.uid,
                username = (updates["username"] as? String) ?: (data["username"] as? String ?: resolvedUsername),
                profileImageUrl = (updates["profileImageURL"] as? String) ?: (data["profileImageURL"] as? String),
                profileImagePath = (updates["profileImagePath"] as? String) ?: (data["profileImagePath"] as? String),
                profileTagline = (updates["profileTagline"] as? String) ?: (data["profileTagline"] as? String),
                profileBio = (updates["profileBio"] as? String) ?: (data["profileBio"] as? String),
                instagramHandle = (updates["instagramHandle"] as? String) ?: (data["instagramHandle"] as? String),
                whatsApp = (updates["whatsApp"] as? String) ?: (data["whatsApp"] as? String),
            )
            return documentReference.get().await().toSharedUser(authUser)
                ?: fallbackUser.copy(username = resolvedUsername)
        }

        syncSessionClaimsIfPossible(authUser)
        syncPublicProfileDocument(
            uid = authUser.uid,
            username = data["username"] as? String ?: resolvedUsername,
            profileImageUrl = data["profileImageURL"] as? String,
            profileImagePath = data["profileImagePath"] as? String,
            profileTagline = data["profileTagline"] as? String,
            profileBio = data["profileBio"] as? String,
            instagramHandle = data["instagramHandle"] as? String,
            whatsApp = data["whatsApp"] as? String,
        )
        return snapshot.toSharedUser(authUser) ?: fallbackUser.copy(username = resolvedUsername)
    }

    private suspend fun refreshAuthToken(authUser: FirebaseUser) {
        authUser.getIdToken(true).await()
    }

    private suspend fun syncSessionClaims(authUser: FirebaseUser) {
        try {
            functions.getHttpsCallable("syncCurrentUserClaims").call(emptyMap<String, Any>()).await()
            refreshAuthToken(authUser)
        } catch (error: FirebaseFunctionsException) {
            if (error.code == FirebaseFunctionsException.Code.NOT_FOUND ||
                error.code == FirebaseFunctionsException.Code.UNIMPLEMENTED
            ) {
                return
            }
            throw error
        }
    }

    /** Claims follow the users document; unchanged documents re-sync at most hourly per account (like iOS). */
    private suspend fun syncSessionClaimsIfPossible(authUser: FirebaseUser, force: Boolean = false) {
        val now = System.currentTimeMillis()
        if (!force && (claimsSyncedAt[authUser.uid]?.let { now - it < CLAIMS_SYNC_COOLDOWN_MILLIS } == true)) return
        claimsSyncedAt[authUser.uid] = now
        runCatching { syncSessionClaims(authUser) }
    }

    private suspend fun resolveCurrentUserAfterAuth(
        authUser: FirebaseUser,
        preferredUsername: String? = null,
        registrationConsent: RegistrationConsentInput? = null,
    ): User {
        return runCatching {
            syncUserDocument(authUser, preferredUsername, registrationConsent)
        }.getOrElse {
            authUser.toSharedUser().copy(username = resolvedUsername(authUser, preferredUsername))
        }
    }

    private suspend fun ensureRegistrationsOpen() {
        val snapshot = firestore.collection("system").document("runtimeConfig").get().await()
        val data = snapshot.data.orEmpty()
        val registrationsEnabled = data["registrationsEnabled"] as? Boolean ?: true
        val lockdown = data["lockdown"] as? Boolean ?: false

        if (!registrationsEnabled || lockdown) {
            error(AppTextResolver.string(R.string.auth_error_registrations_paused))
        }
    }

    private suspend fun ensureRegistrationAllowedForBootstrap(
        authUser: FirebaseUser,
        bootstrapRole: UserRole,
    ) {
        if (bootstrapRole == UserRole.Owner) {
            return
        }

        runCatching {
            ensureRegistrationsOpen()
        }.getOrElse { error ->
            runCatching { authUser.delete().await() }
            throw error
        }
    }

    private suspend fun syncPublicProfileDocument(
        uid: String,
        username: String,
        profileImageUrl: String?,
        profileImagePath: String?,
        profileTagline: String?,
        profileBio: String?,
        instagramHandle: String?,
        whatsApp: String?,
    ) {
        try {
            val documentReference = firestore.collection("userProfiles").document(uid)
            val snapshot = documentReference.get().await()
            val stored = snapshot.data.orEmpty()
            fun same(key: String, value: String?) =
                (stored[key] as? String)?.takeIf { it.isNotBlank() } == value?.takeIf { it.isNotBlank() }
            // Skip the write when the public profile already matches (it used to be rewritten on every refresh).
            if (snapshot.exists() && stored["createdAt"] is com.google.firebase.Timestamp && same("ownerUid", uid) &&
                same("username", username) && same("profileImageURL", profileImageUrl) &&
                same("profileImagePath", profileImagePath) && same("profileTagline", profileTagline) &&
                same("profileBio", profileBio) && same("instagramHandle", instagramHandle) && same("whatsApp", whatsApp)
            ) return
            val createdAt = stored["createdAt"] ?: com.google.firebase.Timestamp.now()
            documentReference.set(
                mapOf(
                    "ownerUid" to uid,
                    "username" to username,
                    "profileImageURL" to (profileImageUrl ?: FieldValue.delete()),
                    "profileImagePath" to (profileImagePath ?: FieldValue.delete()),
                    "profileTagline" to (profileTagline ?: FieldValue.delete()),
                    "profileBio" to (profileBio ?: FieldValue.delete()),
                    "instagramHandle" to (instagramHandle ?: FieldValue.delete()),
                    "whatsApp" to (whatsApp ?: FieldValue.delete()),
                    "createdAt" to createdAt,
                    "updatedAt" to com.google.firebase.Timestamp.now(),
                ),
                com.google.firebase.firestore.SetOptions.merge(),
            ).await()
        } catch (error: FirebaseFirestoreException) {
            if (error.code == FirebaseFirestoreException.Code.PERMISSION_DENIED) {
                return
            }
            throw error
        }
    }

    private suspend fun bootstrapRegisteredUserViaServer(
        username: String,
        whatsApp: String?,
        consent: RegistrationConsentInput,
    ) {
        val normalizedVersion = consent.legalVersionLabel.trim().takeIf { it.isNotEmpty() } ?: "unknown"
        val normalizedSource = consent.consentSource.trim().takeIf { it.isNotEmpty() } ?: "android_register"
        functions.callWithAppCheckRetry(
            "bootstrapRegisteredUser",
            mapOf(
                "username" to username,
                "whatsApp" to (whatsApp ?: ""),
                "registrationConsent" to mapOf(
                    "acceptedTerms" to consent.acceptedTerms,
                    "acceptedPrivacyPolicy" to consent.acceptedPrivacyPolicy,
                    "aiConsentEnabled" to consent.aiConsentEnabled,
                    "legalVersionLabel" to normalizedVersion,
                    "consentSource" to normalizedSource,
                ),
            ),
        )
    }

    private companion object {
        const val CLAIMS_SYNC_COOLDOWN_MILLIS = 60L * 60 * 1000
        val claimsSyncedAt = java.util.concurrent.ConcurrentHashMap<String, Long>()
    }
}

private fun RegistrationConsentInput?.isValidRegistrationConsent(): Boolean {
    val consent = this ?: return false
    return consent.acceptedTerms &&
        consent.acceptedPrivacyPolicy &&
        consent.legalVersionLabel.isNotBlank() &&
        consent.consentSource.isNotBlank()
}

private fun consentPayload(
    consent: RegistrationConsentInput,
): Map<String, Any> {
    val now = Timestamp.now()
    val normalizedVersion = consent.legalVersionLabel.trim().takeIf { it.isNotEmpty() } ?: "unknown"
    val normalizedSource = consent.consentSource.trim().takeIf { it.isNotEmpty() } ?: "android_unknown"
    return mapOf(
        "termsAcceptedAt" to now,
        "privacyAcceptedAt" to now,
        "termsVersion" to normalizedVersion,
        "privacyVersion" to normalizedVersion,
        "legalConsentSource" to normalizedSource,
        "aiConsentGiven" to consent.aiConsentEnabled,
        "aiConsentUpdatedAt" to now,
        "aiConsentSource" to normalizedSource,
    )
}

private fun legacyConsentPayload(
    aiConsentEnabled: Boolean,
    source: String,
): RegistrationConsentInput {
    return RegistrationConsentInput(
        acceptedTerms = true,
        acceptedPrivacyPolicy = true,
        aiConsentEnabled = aiConsentEnabled,
        legalVersionLabel = "legacy",
        consentSource = source,
    )
}

private fun resolvedUsername(
    authUser: FirebaseUser,
    preferredUsername: String?,
): String {
    return sanitizedUsername(
        username = preferredUsername,
        authUserDisplayName = authUser.displayName,
        fallbackEmail = authUser.email.orEmpty(),
    )
}

private fun sanitizedUsername(
    username: String?,
    authUserDisplayName: String?,
    fallbackEmail: String,
): String {
    val candidate = username?.trim()?.takeIf { it.isNotEmpty() }
        ?: authUserDisplayName?.trim()?.takeIf { it.isNotEmpty() }
        ?: fallbackEmail.substringBefore("@").ifBlank { "Skydown User" }
    return candidate.trim().take(32).trim().ifBlank { "Skydown User" }
}

private fun Throwable.toReadableAuthError(): Throwable {
    val firebaseMessage = (this as? FirebaseAuthException)?.errorCode?.let { errorCode ->
        when (errorCode) {
            "ERROR_INVALID_EMAIL" -> "Die E-Mail-Adresse ist ungueltig."
            "ERROR_WRONG_PASSWORD", "ERROR_INVALID_CREDENTIAL" -> "E-Mail oder Passwort stimmen nicht."
            "ERROR_USER_NOT_FOUND" -> "Kein Benutzer mit dieser E-Mail gefunden."
            "ERROR_USER_DISABLED" -> "Dieses Konto wurde deaktiviert."
            "ERROR_EMAIL_ALREADY_IN_USE" -> "Diese E-Mail wird bereits verwendet."
            "ERROR_ACCOUNT_EXISTS_WITH_DIFFERENT_CREDENTIAL" -> "Diese E-Mail ist bereits mit einer anderen Anmeldemethode verknuepft."
            "ERROR_CREDENTIAL_ALREADY_IN_USE" -> "Das Google-Konto wird bereits von einem anderen Benutzer verwendet."
            "ERROR_WEAK_PASSWORD" -> "Das Passwort ist zu schwach."
            "ERROR_REQUIRES_RECENT_LOGIN" -> "Bitte melde dich erneut an, bevor du dein Konto loeschst."
            else -> null
        }
    }

    val functionsMessage = (this as? FirebaseFunctionsException)?.let { error ->
        when (error.code) {
            FirebaseFunctionsException.Code.FAILED_PRECONDITION,
            FirebaseFunctionsException.Code.ABORTED ->
                when ((error.details as? Map<*, *>)?.get("reason")) {
                    "account_deletion_requires_order_review" -> AppTextResolver.string(R.string.auth_delete_order_review)
                    "account_deletion_requires_subscription_review" -> AppTextResolver.string(R.string.auth_delete_subscription_review)
                    "account_deletion_in_progress" -> AppTextResolver.string(R.string.auth_delete_in_progress)
                    "account_deletion_cleanup_incomplete", "account_deletion_state_review" -> AppTextResolver.string(R.string.auth_delete_incomplete)
                    else -> if (error.code == FirebaseFunctionsException.Code.ABORTED) {
                        AppTextResolver.string(R.string.auth_delete_status_unclear)
                    } else {
                        "Bitte melde dich erneut an, bevor du dein Konto löschst."
                    }
                }
            FirebaseFunctionsException.Code.UNAUTHENTICATED ->
                "Bitte melde dich an, bevor du dein Konto löschst."
            FirebaseFunctionsException.Code.NOT_FOUND,
            FirebaseFunctionsException.Code.UNIMPLEMENTED ->
                "Die serverseitige Kontolöschung ist noch nicht verfügbar."
            else -> error.message
        }
    }

    return IllegalStateException(
        firebaseMessage ?: functionsMessage ?: message ?: "Authentifizierung fehlgeschlagen.",
    )
}
