package com.nash.skyos.ui.viewmodel

import android.content.ContentResolver
import android.net.Uri
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.google.firebase.firestore.ListenerRegistration
import com.nash.skyos.R
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.AppTextResolver
import com.nash.skyos.ui.model.ProfileGalleryItem
import com.nash.skyos.ui.model.ProfileMediaType
import com.skydown.shared.model.ProfileUpdateInput
import com.skydown.shared.model.User
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class ProfileUiState(
    val accountRevision: Long = 0,
    val currentUser: User? = null,
    val username: String = "",
    val whatsApp: String = "",
    val profileTagline: String = "",
    val profileBio: String = "",
    val instagramHandle: String = "",
    val galleryItems: List<ProfileGalleryItem> = emptyList(),
    val isEditing: Boolean = false,
    val isSavingProfile: Boolean = false,
    val isUploadingAvatar: Boolean = false,
    val isUploadingMedia: Boolean = false,
    val toastMessage: String? = null,
    val errorMessage: String? = null,
) {
    val filteredItems: List<ProfileGalleryItem>
        get() = galleryItems

    val imageCount: Int
        get() = galleryItems.count { it.type == ProfileMediaType.Image }

    val canEditCurrentProfile: Boolean
        get() = currentUser?.id != null
}

fun ProfileUiState.forSession(user: User?, changed: Boolean): ProfileUiState {
    val refresh = changed || !isEditing
    return copy(currentUser = user, accountRevision = accountRevision + if (changed) 1 else 0,
        username = if (refresh) user?.username.orEmpty() else username,
        whatsApp = if (refresh) user?.whatsApp.orEmpty() else whatsApp,
        profileTagline = if (refresh) user?.profileTagline.orEmpty() else profileTagline,
        profileBio = if (refresh) user?.profileBio.orEmpty() else profileBio,
        instagramHandle = if (refresh) user?.instagramHandle.orEmpty() else instagramHandle,
        galleryItems = if (changed) emptyList() else galleryItems,
        isEditing = !changed && isEditing && user != null,
        isSavingProfile = !changed && isSavingProfile,
        isUploadingAvatar = !changed && isUploadingAvatar,
        isUploadingMedia = !changed && isUploadingMedia,
        toastMessage = if (changed) null else toastMessage, errorMessage = null)
}

class ProfileViewModel : ViewModel() {
    private val authService = AppContainer.authService
    private val repository = AppContainer.userProfileRepository
    private val _uiState = MutableStateFlow(ProfileUiState())
    val uiState: StateFlow<ProfileUiState> = _uiState.asStateFlow()
    private var galleryListener: ListenerRegistration? = null
    private var accountGeneration = 0L
    private var observedSessionGeneration = -1L

    init {
        viewModelScope.launch {
            combine(AppContainer.currentUser, com.nash.skyos.data.AppSessionStore.sessionGeneration) { user, epoch -> user to epoch }
                .collectLatest { (user, epoch) ->
                val identityChanged = _uiState.value.currentUser?.id != user?.id || observedSessionGeneration != epoch
                observedSessionGeneration = epoch
                if (identityChanged) accountGeneration++
                _uiState.update { it.forSession(user, identityChanged) }
                observeGallery(user?.id)
            }
        }
    }

    fun setEditing(enabled: Boolean) {
        _uiState.update { state ->
            if (enabled && state.canEditCurrentProfile) {
                state.copy(
                    isEditing = true,
                    errorMessage = null,
                )
            } else {
                state.copy(
                    isEditing = false,
                    username = state.currentUser?.username.orEmpty(),
                    whatsApp = state.currentUser?.whatsApp.orEmpty(),
                    profileTagline = state.currentUser?.profileTagline.orEmpty(),
                    profileBio = state.currentUser?.profileBio.orEmpty(),
                    instagramHandle = state.currentUser?.instagramHandle.orEmpty(),
                    errorMessage = null,
                )
            }
        }
    }

    fun updateUsername(value: String) {
        _uiState.update { it.copy(username = value) }
    }

    fun updateWhatsApp(value: String) {
        _uiState.update { it.copy(whatsApp = value) }
    }

    fun updateProfileTagline(value: String) {
        _uiState.update { it.copy(profileTagline = value) }
    }

    fun updateProfileBio(value: String) {
        _uiState.update { it.copy(profileBio = value) }
    }

    fun updateInstagramHandle(value: String) {
        _uiState.update { it.copy(instagramHandle = value) }
    }

    fun saveProfile() {
        val identity = accountGeneration
        val uid = _uiState.value.currentUser?.id ?: return
        viewModelScope.launch {
            if (!isCurrent(uid, identity)) return@launch
            val current = _uiState.value
            val trimmedUsername = current.username.trim()
            if (trimmedUsername.isEmpty()) {
                postError(AppTextResolver.string(R.string.auth_validation_username_required))
                return@launch
            }

            _uiState.update { it.copy(isSavingProfile = true, errorMessage = null) }
            val result = authService.updateCurrentProfile(
                ProfileUpdateInput(
                    username = trimmedUsername,
                    whatsApp = current.whatsApp,
                    profileTagline = current.profileTagline,
                    profileBio = current.profileBio,
                    instagramHandle = current.instagramHandle,
                ),
            )
            if (!isCurrent(uid, identity)) return@launch
            if (result.isSuccess) {
                AppContainer.refreshCurrentUser()
                if (!isCurrent(uid, identity)) return@launch
                _uiState.update { it.copy(isSavingProfile = false, isEditing = false) }
                postSuccess("Profil gespeichert.")
            } else {
                failProfileSave(result.exceptionOrNull()?.message ?: "Profil konnte nicht gespeichert werden.")
            }
        }
    }

    fun uploadAvatar(uri: Uri, contentResolver: ContentResolver) {
        val userId = _uiState.value.currentUser?.id ?: return
        val identity = accountGeneration
        viewModelScope.launch {
            if (!isCurrent(userId, identity)) return@launch
            setAvatarUploadLoading()
            val result = repository.uploadAvatar(
                userId = userId,
                uri = uri,
                contentResolver = contentResolver,
            )
            if (!isCurrent(userId, identity)) return@launch
            if (result.isSuccess) {
                AppContainer.refreshCurrentUser()
                if (!isCurrent(userId, identity)) return@launch
                finalizeAvatarUpload()
                postSuccess("Profilbild aktualisiert.")
            } else {
                failAvatarUpload(result.exceptionOrNull()?.message ?: "Profilbild konnte nicht geladen werden.")
            }
        }
    }

    fun uploadMedia(type: ProfileMediaType, uri: Uri, contentResolver: ContentResolver) {
        val userId = _uiState.value.currentUser?.id ?: return
        val identity = accountGeneration
        viewModelScope.launch {
            if (!isCurrent(userId, identity)) return@launch
            setMediaUploadLoading()
            val result = repository.uploadGallery(
                userId = userId,
                uri = uri,
                contentResolver = contentResolver,
                type = type,
            )
            if (!isCurrent(userId, identity)) return@launch
            if (result.isSuccess) {
                finalizeMediaUpload()
                postSuccess("Bild hochgeladen.")
            } else {
                failMediaUpload(result.exceptionOrNull()?.message ?: "Upload fehlgeschlagen.")
            }
        }
    }

    fun deleteAvatar() {
        val userId = _uiState.value.currentUser?.id ?: return
        val identity = accountGeneration
        viewModelScope.launch {
            if (!isCurrent(userId, identity)) return@launch
            setAvatarUploadLoading()
            val result = repository.deleteAvatar(userId)
            if (!isCurrent(userId, identity)) return@launch
            if (result.isSuccess) {
                AppContainer.refreshCurrentUser()
                if (!isCurrent(userId, identity)) return@launch
                finalizeAvatarUpload()
                postSuccess("Profilbild entfernt.")
            } else {
                failAvatarUpload(result.exceptionOrNull()?.message ?: "Profilbild konnte nicht entfernt werden.")
            }
        }
    }

    fun deleteGalleryItem(item: ProfileGalleryItem) {
        val userId = _uiState.value.currentUser?.id ?: return
        if (item.ownerId != userId) return
        val identity = accountGeneration
        viewModelScope.launch {
            if (!isCurrent(userId, identity)) return@launch
            setMediaUploadLoading()
            val result = repository.deleteGalleryItem(userId, item)
            if (!isCurrent(userId, identity)) return@launch
            if (result.isSuccess) {
                _uiState.update {
                    it.copy(
                        isUploadingMedia = false,
                        galleryItems = it.galleryItems.filterNot { galleryItem -> galleryItem.id == item.id },
                    )
                }
                postSuccess("Bild entfernt.")
            } else {
                failMediaUpload(result.exceptionOrNull()?.message ?: "Bild konnte nicht entfernt werden.")
            }
        }
    }

    fun clearMessages() {
        _uiState.update { it.copy(toastMessage = null, errorMessage = null) }
    }

    override fun onCleared() {
        super.onCleared()
        galleryListener?.remove()
    }

    private fun observeGallery(userId: String?) {
        val identity = accountGeneration
        galleryListener?.remove()
        _uiState.update { it.copy(galleryItems = emptyList()) }

        if (userId.isNullOrBlank()) return

        galleryListener = repository.observeGallery(userId) { result ->
            if (!isCurrent(userId, identity)) return@observeGallery
            result.onSuccess { items ->
                _uiState.update { it.copy(galleryItems = items) }
            }.onFailure { error ->
                postError(error.message ?: "Profilgalerie konnte nicht geladen werden.")
            }
        }
    }

    private fun isCurrent(uid: String, identity: Long): Boolean = identity == accountGeneration &&
        _uiState.value.currentUser?.id == uid && AppContainer.currentUser.value?.id == uid &&
        observedSessionGeneration == com.nash.skyos.data.AppSessionStore.sessionGeneration.value

    private fun postSuccess(message: String) {
        _uiState.update { it.copy(toastMessage = message, errorMessage = null) }
    }

    private fun postError(message: String) {
        _uiState.update { it.copy(errorMessage = message, toastMessage = null) }
    }

    private fun failProfileSave(message: String) {
        _uiState.update {
            it.copy(
                isSavingProfile = false,
                errorMessage = message,
            )
        }
    }

    private fun setAvatarUploadLoading() {
        _uiState.update { it.copy(isUploadingAvatar = true, errorMessage = null) }
    }

    private fun finalizeAvatarUpload() {
        _uiState.update { it.copy(isUploadingAvatar = false) }
    }

    private fun failAvatarUpload(message: String) {
        _uiState.update {
            it.copy(
                isUploadingAvatar = false,
                errorMessage = message,
            )
        }
    }

    private fun setMediaUploadLoading() {
        _uiState.update { it.copy(isUploadingMedia = true, errorMessage = null) }
    }

    private fun finalizeMediaUpload() {
        _uiState.update { it.copy(isUploadingMedia = false) }
    }

    private fun failMediaUpload(message: String) {
        _uiState.update {
            it.copy(
                isUploadingMedia = false,
                errorMessage = message,
            )
        }
    }
}
