package com.nash.skyos.data

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.ListenerRegistration
import com.google.firebase.functions.FirebaseFunctions
import com.google.firebase.functions.FirebaseFunctionsException
import com.nash.skyos.R
import com.nash.skyos.data.repository.toSharedUser
import com.skydown.shared.model.User
import com.skydown.shared.model.UserRole
import com.skydown.shared.model.resolvedAiHistoryRetentionDays
import com.skydown.shared.model.resolvedQuotaPlan
import com.skydown.shared.model.resolvedRole
import kotlinx.coroutines.tasks.await
import com.skydown.shared.model.isPlatformOwner

class AdminUserManagementRepository(
    private val firestore: FirebaseFirestore = FirebaseFirestore.getInstance(),
    private val functions: FirebaseFunctions = FirebaseFunctions.getInstance("us-central1"),
) {
    private val collectionName = "users"

    fun observeUsers(onChange: (Result<List<User>>) -> Unit): ListenerRegistration {
        val lease = AppSessionStore.currentUser.value?.id?.let(AppSessionStore::captureSession)
        return firestore.collection(collectionName).addSnapshotListener { snapshot, error ->
            if (lease == null || !AppSessionStore.isCurrent(lease) || FirebaseAuth.getInstance().currentUser?.uid != lease.uid ||
                AppSessionStore.currentUser.value?.isPlatformOwner != true) return@addSnapshotListener
            if (error != null) {
                onChange(Result.failure(error))
                return@addSnapshotListener
            }

            val users = snapshot?.documents
                .orEmpty()
                .filterNot { document ->
                    val accountStatus = document.getString("accountStatus")
                        ?.trim()
                        ?.lowercase()
                    val mergedIntoUid = document.getString("mergedIntoUid")
                        ?.trim()
                        ?.takeIf { it.isNotEmpty() }
                    accountStatus == "migrated" || mergedIntoUid != null
                }
                .mapNotNull { document -> document.toSharedUser() }
                .sortedWith(::compareUsers)

            onChange(Result.success(users))
        }
    }

    suspend fun updateUser(user: User): Result<Unit> {
        return runCatching {
            val session = OwnerOperationSession { FirebaseAuth.getInstance().currentUser?.uid }
            session.validate()
            val userId = user.id?.takeIf { it.isNotBlank() }
                ?: error(AppTextResolver.string(R.string.admin_user_error_invalid_user_id))
            val result = functions.getHttpsCallable("setManagedUserSettings").call(mapOf(
                "uid" to userId, "role" to user.resolvedRole.rawValue,
                "expectedRevision" to (user.managedSettingsRevision ?: 0L),
                "settings" to mapOf(
                    "quotaPlan" to user.resolvedQuotaPlan.rawValue,
                    "aiAccessEnabled" to user.aiAccessEnabled,
                    "aiTextRequestsPerDay" to user.aiTextRequestsPerDay,
                    "aiVisualRequestsPerDay" to user.aiVisualRequestsPerDay,
                    "aiAgentRequestsPerDay" to user.aiAgentRequestsPerDay,
                    "aiHistoryRetentionDays" to user.resolvedAiHistoryRetentionDays,
                    "canManageMusicCatalog" to user.canManageMusicCatalog,
                    "canManageVideoCatalog" to user.canManageVideoCatalog,
                    "canModerateProfiles" to user.canModerateProfiles,
                ),
            )).await()
            session.validate()
            val data = result.data as? Map<*, *>
            check(data?.get("uid") == userId && data["settingsApplied"] == true && data["claimsSynced"] == true) {
                "Speicherung nicht vollständig bestätigt. Serverstand prüfen."
            }
        }
    }

    suspend fun deleteUser(user: User): Result<Unit> {
        return runCatching {
            val session = OwnerOperationSession { FirebaseAuth.getInstance().currentUser?.uid }
            session.validate()
            val userId = user.id?.takeIf { it.isNotBlank() && !user.isPlatformOwner }
                ?: error(AppTextResolver.string(R.string.admin_user_error_invalid_user_id))
            val result = try {
                functions.getHttpsCallable("ownerDeleteUserAccount").call(mapOf("uid" to userId)).await()
            } catch (error: FirebaseFunctionsException) {
                session.validate()
                throw IllegalStateException(readableDeleteError(error), error)
            }
            session.validate()
            check((result.data as? Map<*, *>)?.get("deleted") == true) {
                AppTextResolver.string(R.string.settings_user_delete_account_incomplete)
            }
        }
    }
}

private fun readableDeleteError(error: FirebaseFunctionsException): String {
    val reason = (error.details as? Map<*, *>)?.get("reason") as? String
    return when {
        error.code == FirebaseFunctionsException.Code.FAILED_PRECONDITION && reason in setOf("owner_target", "self_target") ->
            AppTextResolver.string(R.string.settings_user_delete_account_protected)
        error.code == FirebaseFunctionsException.Code.FAILED_PRECONDITION ->
            AppTextResolver.string(R.string.settings_user_delete_account_incomplete)
        error.code == FirebaseFunctionsException.Code.PERMISSION_DENIED ->
            AppTextResolver.string(R.string.settings_user_delete_account_owner_only)
        error.code == FirebaseFunctionsException.Code.NOT_FOUND ->
            AppTextResolver.string(R.string.settings_user_delete_account_not_deployed)
        else -> error.message ?: AppTextResolver.string(R.string.settings_user_delete_account_incomplete)
    }
}


private fun compareUsers(left: User, right: User): Int {
    val roleDifference = roleSortRank(left.resolvedRole) - roleSortRank(right.resolvedRole)
    if (roleDifference != 0) {
        return roleDifference
    }

    val leftName = left.username.trim().lowercase()
    val rightName = right.username.trim().lowercase()
    if (leftName != rightName) {
        return leftName.compareTo(rightName)
    }

    return left.email.lowercase().compareTo(right.email.lowercase())
}

private fun roleSortRank(role: UserRole): Int {
    return when (role) {
        UserRole.Owner -> 0
        UserRole.Admin -> 1
        UserRole.Subadmin -> 2
        UserRole.User -> 3
    }
}
