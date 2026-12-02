package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.google.firebase.auth.FirebaseAuth
import com.nash.skyos.data.MerchCatalogMaintenanceRepository
import com.nash.skyos.data.MerchMaintenanceRecord
import com.nash.skyos.data.MerchMaintenanceOption
import com.nash.skyos.data.MerchMaintenanceCategory
import com.skydown.shared.model.MerchSizeGuide
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import android.content.ContentResolver
import android.net.Uri
import com.nash.skyos.data.EditableImageAssetRepository
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.MerchOwnerAccessFailure
import com.skydown.shared.model.isPlatformOwner

data class MerchMaintenanceState(val records: List<MerchMaintenanceRecord> = emptyList(),
    val busy: Boolean = true, val invalidated: Boolean = false, val message: String? = null,
    val editing: MerchMaintenanceRecord? = null, val name: String = "", val description: String = "",
    val options: List<MerchMaintenanceOption> = emptyList(), val categoryId: String = "",
    val categories: List<MerchMaintenanceCategory> = emptyList(), val referencesReady: Boolean = false, val productImages: List<String> = emptyList(),
    val coverImage: String = "", val sizeGuide: MerchSizeGuide? = null)

class MerchCatalogMaintenanceViewModel : ViewModel() {
    private val repository = MerchCatalogMaintenanceRepository()
    private val imageRepository = EditableImageAssetRepository()
    private val auth = FirebaseAuth.getInstance()
    private val uid = auth.currentUser?.uid
    private val openingLease = uid?.let(AppSessionStore::captureSession)
    private val mutable = MutableStateFlow(MerchMaintenanceState())
    private var catalogLoadInFlight = false
    val state = mutable.asStateFlow()
    private val listener = FirebaseAuth.AuthStateListener {
        if (it.currentUser?.uid != uid) mutable.value = MerchMaintenanceState(busy = false, invalidated = true,
            message = "Konto gewechselt. Pflege bitte neu öffnen.")
    }
    init {
        auth.addAuthStateListener(listener)
        viewModelScope.launch {
            AppSessionStore.sessionGeneration.collect {
                if (!active()) invalidate()
            }
        }
        if (uid == null) mutable.value = MerchMaintenanceState(busy = false, invalidated = true,
            message = "Bitte mit dem Owner-Konto anmelden.") else reload()
    }
    private fun invalidate() {
        mutable.value = MerchMaintenanceState(busy = false, invalidated = true,
            message = "Konto oder Rolle geändert. Pflege bitte neu öffnen.")
    }
    private fun active(error: Exception? = null): Boolean {
        if (error != null && MerchOwnerAccessFailure.isDenied(error)) invalidate()
        return uid != null && auth.currentUser?.uid == uid && !mutable.value.invalidated &&
        openingLease != null && AppSessionStore.isCurrent(openingLease) &&
        AppSessionStore.currentUser.value?.isPlatformOwner == true
    }
    fun reload() {
        if (!active() || catalogLoadInFlight) return
        catalogLoadInFlight = true
        mutable.value = mutable.value.copy(busy = true, referencesReady = false, editing = null, message = null)
        viewModelScope.launch {
            try {
                val catalog = repository.load(requireNotNull(uid))
                if (active()) mutable.value = MerchMaintenanceState(records = catalog.records,
                    categories = catalog.categories, referencesReady = true, busy = false)
            } catch (error: Exception) {
                if (error is CancellationException) throw error
                if (active(error)) mutable.value = mutable.value.copy(busy = false, message = error.localizedMessage)
            } finally { catalogLoadInFlight = false }
        }
    }
    fun edit(record: MerchMaintenanceRecord?) {
        if (!active() || mutable.value.busy) return
        mutable.value = mutable.value.copy(editing = record, name = record?.name.orEmpty(), description = record?.description.orEmpty(),
            options = record?.options.orEmpty(), categoryId = record?.categoryId.orEmpty(),
            productImages = record?.productImages.orEmpty(), coverImage = record?.coverImage.orEmpty(),
            sizeGuide = record?.sizeGuide, message = null)
    }
    fun text(name: String, description: String) {
        if (active() && !mutable.value.busy) mutable.value = mutable.value.copy(name = name, description = description)
    }
    fun option(value: MerchMaintenanceOption) {
        if (active() && !mutable.value.busy) mutable.value = mutable.value.copy(
            options = mutable.value.options.map { if (it.id == value.id) value else it })
    }
    fun addOption(color: String, size: String) {
        val draft = mutable.value
        if (!active() || draft.busy || draft.editing == null) return
        val normalizedColor = color.trim()
        val normalizedSize = size.trim()
        if (draft.options.size >= 200 || normalizedSize.isBlank() || normalizedSize.length > 100 || normalizedColor.length > 100) {
            mutable.value = draft.copy(message = "Maximal 200 Varianten; Größe erforderlich, Farbe/Größe maximal 100 Zeichen.")
            return
        }
        if (draft.options.any { it.color.trim().equals(normalizedColor, true) && it.size.trim().equals(normalizedSize, true) }) {
            mutable.value = draft.copy(message = "Diese Farbe-/Größenkombination ist bereits vorhanden.")
            return
        }
        val id = "variant-${java.util.UUID.randomUUID()}"
        mutable.value = draft.copy(options = draft.options + MerchMaintenanceOption(id, normalizedColor, normalizedSize,
            id.uppercase(java.util.Locale.ROOT), emptyList()), message = "Variante vorbereitet – nach Speichern weiterhin ohne Preis und gesperrt.")
    }
    fun removeUnsavedOption(id: String) {
        val draft = mutable.value
        if (active() && !draft.busy && draft.editing?.options?.none { it.id == id } == true) {
            mutable.value = draft.copy(options = draft.options.filterNot { it.id == id })
        }
    }
    fun uploadVariantImage(expectedProductId: String, optionId: String, uri: Uri, resolver: ContentResolver) {
        val draft = mutable.value
        val productId = draft.editing?.id ?: return
        if (productId != expectedProductId) return
        val option = draft.options.singleOrNull { it.id == optionId } ?: return
        if (!active() || draft.busy || option.images.filter(String::isNotBlank).size >= 8) return
        mutable.value = draft.copy(busy = true, message = null)
        viewModelScope.launch {
            try {
                val result = withContext(Dispatchers.IO) {
                    check(active()) { "Konto hat sich geändert." }
                    imageRepository.uploadImageAsset(uri, resolver).getOrThrow()
                }
                if (active() && mutable.value.editing?.id == productId) {
                    mutable.value = mutable.value.copy(busy = false,
                        options = mutable.value.options.map {
                            if (it.id == optionId) it.copy(images = it.images.filter(String::isNotBlank) + result.downloadUrl) else it
                        }, message = "Bild hochgeladen. Die Zuordnung wird erst mit Speichern veröffentlicht.")
                }
            } catch (error: Exception) {
                if (error is CancellationException) throw error
                if (active(error)) mutable.value = mutable.value.copy(busy = false, message = error.localizedMessage)
            }
        }
    }
    fun images(images: List<String>) {
        if (active() && !mutable.value.busy && images.size <= 8) mutable.value = mutable.value.copy(productImages = images)
    }
    fun cover(image: String) {
        if (active() && !mutable.value.busy && (image.isBlank() || image in mutable.value.productImages)) {
            mutable.value = mutable.value.copy(coverImage = image)
        }
    }
    fun sizeGuide(guide: MerchSizeGuide) {
        if (active() && !mutable.value.busy) mutable.value = mutable.value.copy(sizeGuide = guide)
    }
    fun resetSizeGuide() {
        if (active() && !mutable.value.busy) mutable.value = mutable.value.copy(sizeGuide = mutable.value.editing?.sizeGuide)
    }
    fun uploadProductImage(expectedProductId: String, uri: Uri, resolver: ContentResolver) {
        if (!active() || mutable.value.busy || mutable.value.editing?.id != expectedProductId || mutable.value.productImages.size >= 8) return
        mutable.value = mutable.value.copy(busy = true, message = null)
        viewModelScope.launch {
            try {
                val uploaded = withContext(Dispatchers.IO) {
                    check(active()) { "Konto hat sich geändert." }
                    imageRepository.uploadImageAsset(uri, resolver).getOrThrow()
                }
                if (active() && mutable.value.editing?.id == expectedProductId) mutable.value = mutable.value.copy(
                    busy = false, productImages = mutable.value.productImages + uploaded.downloadUrl,
                    message = "Bild hochgeladen. Bitte speichern, um es dem Piece zuzuordnen.")
            } catch (error: Exception) {
                if (error is CancellationException) throw error
                if (active(error)) mutable.value = mutable.value.copy(busy = false, message = error.localizedMessage)
            }
        }
    }
    fun category(id: String) {
        if (active() && !mutable.value.busy && (id.isEmpty() || mutable.value.categories.any { it.id == id })) {
            mutable.value = mutable.value.copy(categoryId = id)
        }
    }
    fun saveCategory(category: MerchMaintenanceCategory, creating: Boolean, completed: () -> Unit) {
        if (!active() || mutable.value.busy || !mutable.value.referencesReady || mutable.value.editing != null) return
        mutable.value = mutable.value.copy(busy = true, message = null)
        viewModelScope.launch {
            try {
                repository.saveCategory(requireNotNull(uid), category, creating)
                if (active()) { completed(); reload() }
            } catch (error: Exception) {
                if (error is CancellationException) throw error
                if (active(error)) mutable.value = mutable.value.copy(busy = false, message = error.localizedMessage)
            }
        }
    }
    fun uploadCategoryImage(categoryId: String, uri: Uri, resolver: ContentResolver, completed: (String) -> Unit) {
        if (!active() || mutable.value.busy || mutable.value.editing != null || categoryId.isBlank()) return
        mutable.value = mutable.value.copy(busy = true, message = null)
        viewModelScope.launch {
            try {
                val result = withContext(Dispatchers.IO) {
                    check(active()) { "Konto hat sich geändert." }
                    imageRepository.uploadImageAsset(uri, resolver).getOrThrow()
                }
                if (active() && mutable.value.editing == null) {
                    completed(result.downloadUrl)
                    mutable.value = mutable.value.copy(busy = false, message = "Kategoriebild hochgeladen. Die Zuordnung ist noch nicht gespeichert.")
                }
            } catch (error: Exception) {
                if (error is CancellationException) throw error
                if (active(error)) mutable.value = mutable.value.copy(busy = false, message = error.localizedMessage)
            }
        }
    }
    suspend fun createDraft(id: String, name: String, description: String, colors: List<String>, sizes: List<String>, categoryId: String): Boolean {
        if (!active() || mutable.value.busy || mutable.value.editing != null) return false
        mutable.value = mutable.value.copy(busy = true, message = null)
        return try {
            repository.createDraft(requireNotNull(uid), id, name, description, colors, sizes, categoryId)
            kotlinx.coroutines.currentCoroutineContext().ensureActive()
            if (active()) { reload(); true } else false
        } catch (error: Exception) {
            if (active(error)) mutable.value = mutable.value.copy(busy = false, message = "Anlegen nicht bestätigt. Entwurf bleibt erhalten; Serverbestand vor Wiederholung prüfen. " + error.localizedMessage)
            if (error is CancellationException) throw error
            false
        }
    }
    fun archive() {
        val draft = mutable.value
        val record = draft.editing ?: return
        if (!active() || draft.busy || record.archived) return
        mutable.value = draft.copy(busy = true, message = null)
        viewModelScope.launch {
            try {
                repository.archive(requireNotNull(uid), record.id)
                if (active()) reload()
            } catch (error: Exception) {
                if (error is CancellationException) throw error
                if (active(error)) mutable.value = mutable.value.copy(busy = false, message = error.localizedMessage)
            }
        }
    }
    fun save() {
        val draft = mutable.value
        val record = draft.editing ?: return
        if (!active() || draft.busy) return
        mutable.value = draft.copy(busy = true, message = null)
        viewModelScope.launch {
            try {
                repository.saveText(requireNotNull(uid), record.id, draft.name, draft.description, draft.options, draft.categoryId, draft.productImages, draft.coverImage, draft.sizeGuide)
                if (active()) reload()
            } catch (error: Exception) {
                if (error is CancellationException) throw error
                if (active(error)) mutable.value = mutable.value.copy(busy = false, message = error.localizedMessage)
            }
        }
    }
    override fun onCleared() { auth.removeAuthStateListener(listener) }
}
