package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.google.firebase.firestore.ListenerRegistration
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.FirebaseFirestoreException
import java.io.IOException
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.AppCartStore
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.AppTextResolver
import com.nash.skyos.R
import com.nash.skyos.ui.model.ShopUiState
import com.nash.skyos.ui.model.MerchProductOptions
import com.skydown.shared.model.MerchandiseItem
import com.skydown.shared.model.isPlatformOwner
import com.nash.skyos.model.catalog.MerchCartAccess
import com.nash.skyos.model.catalog.MerchCartBlocker
import com.nash.skyos.model.catalog.MerchCartSelectionFailure
import com.nash.skyos.model.catalog.MerchCartSelectionPolicy
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

class ShopViewModel : ViewModel() {
    private val merchandiseService = AppContainer.merchandiseService
    private val merchStoreStatusRepository = AppContainer.merchStoreStatusRepository
    private val _uiState = MutableStateFlow(
        ShopUiState(),
    )
    val uiState: StateFlow<ShopUiState> = _uiState.asStateFlow()
    private var storeStatusListener: ListenerRegistration? = null
    private var categoryListener: ListenerRegistration? = null
    private var categoryData: Map<String, Map<String, Any>> = emptyMap()
    private var allItems: List<MerchandiseItem> = emptyList()
    private var refreshGeneration = 0L
    private var cartReturnChoice: com.nash.skyos.ui.model.MerchDetailChoice? = null

    init {
        viewModelScope.launch {
            refreshState()
        }
        observeStoreStatus()
        categoryListener = FirebaseFirestore.getInstance().collection("merchCategories")
            .addSnapshotListener { snapshot, _ ->
                categoryData = snapshot?.documents?.associate { it.id to it.data.orEmpty() }.orEmpty()
                applyVisibleItems()
            }
        viewModelScope.launch {
            AppSessionStore.sessionGeneration.collect { generation ->
                if (cartReturnChoice?.sessionGeneration != generation) cartReturnChoice = null
            }
        }
        viewModelScope.launch {
            AppContainer.currentUser.collectLatest { user ->
                _uiState.update {
                    it.copy(
                        isLoggedIn = user != null,
                        isAdmin = user?.isPlatformOwner == true,
                    )
                }
                applyVisibleItems()
            }
        }
    }

    fun toggleStoreOpen() {
        if (!_uiState.value.isAdmin) {
            postErrorToast(AppTextResolver.string(R.string.shop_toast_owner_only_store_toggle))
            return
        }

        viewModelScope.launch {
            val nextState = !_uiState.value.isStoreOpen
            _uiState.update { it.copy(isUpdatingStoreState = true) }
            val result = merchStoreStatusRepository.updateStoreOpen(nextState)

            if (result.isSuccess) {
                postSuccessToast(
                    if (nextState) {
                        AppTextResolver.string(R.string.shop_toast_store_opened)
                    } else {
                        AppTextResolver.string(R.string.shop_toast_store_closed)
                    },
                    isUpdatingStoreState = false,
                )
            } else {
                postErrorToast(
                    result.exceptionOrNull()?.message
                        ?: AppTextResolver.string(R.string.shop_error_store_status_update_failed),
                    isUpdatingStoreState = false,
                )
            }
        }
    }

    fun selectItem(item: MerchandiseItem) {
        _uiState.update { it.copy(selectedItem = item) }
    }

    fun dismissSelectedItem() {
        _uiState.update { it.copy(selectedItem = null) }
    }

    internal fun rememberCartReturnChoice(choice: com.nash.skyos.ui.model.MerchDetailChoice) {
        if (choice.accountId == AppContainer.currentUser.value?.id &&
            choice.sessionGeneration == AppSessionStore.sessionGeneration.value) cartReturnChoice = choice
    }

    internal fun detailChoice(productId: String?): com.nash.skyos.ui.model.MerchDetailChoice? =
        cartReturnChoice?.takeIf { it.productId == productId && it.accountId == AppContainer.currentUser.value?.id &&
            it.sessionGeneration == AppSessionStore.sessionGeneration.value }

    fun clearError() {
        clearTransientMessages(clearError = true, clearToast = false)
    }

    fun clearToast() {
        clearTransientMessages(clearError = false, clearToast = true)
    }

    private fun cartSelectionAccountID(): String = AppContainer.currentUser.value?.id
        ?: throw MerchCartSelectionFailure(MerchCartBlocker.LOGIN_OR_CLOSED)

    private fun requireCartSelectionSession(uid: String, expectedAccountID: String?, expectedSessionGeneration: Long) {
        if (uid != expectedAccountID || AppContainer.currentUser.value?.id != expectedAccountID || AppSessionStore.sessionGeneration.value != expectedSessionGeneration) {
            throw MerchCartSelectionFailure(MerchCartBlocker.STATE_CHANGED)
        }
    }

    fun addSelectionToCart(
        item: MerchandiseItem,
        size: String,
        color: String?,
        quantity: Int,
        expectedAccountID: String?,
        expectedSessionGeneration: Long,
    ): Result<Unit> {
        return runCatching {
            val uid = cartSelectionAccountID()
            requireCartSelectionSession(uid, expectedAccountID, expectedSessionGeneration)
            val currentItem = allItems.singleOrNull { it.id == item.id }
            val visibleItem = filterVisibleItems(allItems,
                isAdmin = AppContainer.currentUser.value?.isPlatformOwner == true).singleOrNull { it.id == item.id }
            if (currentItem == null || !MerchProductOptions.samePurchaseSource(item, currentItem) ||
                visibleItem == null) {
                throw MerchCartSelectionFailure(MerchCartBlocker.STATE_CHANGED)
            }
            AppCartStore.commitAddition(uid) { currentItems ->
                requireCartSelectionSession(uid, expectedAccountID, expectedSessionGeneration)
                MerchCartSelectionPolicy.addSelection(
                    currentItems = currentItems,
                    item = currentItem,
                    size = size,
                    color = color,
                    quantity = quantity,
                    access = MerchCartAccess(
                        isStoreOpen = _uiState.value.isStoreOpen,
                        isLoggedIn = AppContainer.currentUser.value != null,
                    ),
                ).getOrThrow()
            }

        }.recoverCatching { error ->
            val blockerMessage = when ((error as? MerchCartSelectionFailure)?.blocker) {
                MerchCartBlocker.LOGIN_OR_CLOSED, MerchCartBlocker.STATE_CHANGED -> R.string.shop_cart_add_state_changed
                MerchCartBlocker.PRODUCT_UNAVAILABLE, MerchCartBlocker.VARIANT_UNAVAILABLE -> R.string.shop_detail_blocker_not_available
                MerchCartBlocker.QUANTITY_LIMIT -> R.string.shop_cart_add_quantity_limit
                MerchCartBlocker.CAPACITY_LIMIT -> R.string.shop_cart_add_capacity_limit
                MerchCartBlocker.PRICE_CHANGED -> R.string.shop_cart_add_price_changed
                MerchCartBlocker.STORAGE -> R.string.shop_cart_add_storage_error
                null -> null
            }
            throw IllegalStateException(blockerMessage?.let { AppTextResolver.string(it) }
                ?: error.message ?: AppTextResolver.string(R.string.shop_error_variant_add_failed), error)
        }
    }

    fun refresh() {
        viewModelScope.launch {
            refreshState()
        }
    }

    private suspend fun refreshState() {
        val generation = ++refreshGeneration
        _uiState.update {
            it.copy(
                isCatalogLoading = true,
                errorMessage = null,
            )
        }
        val itemsResult = merchandiseService.loadItems()
        if (generation != refreshGeneration) return
        val user = AppContainer.currentUser.value
        val isAdmin = user?.isPlatformOwner == true
        // A successful empty result is authoritative; a failed read is not an empty catalog.
        itemsResult.onSuccess { allItems = it }
        itemsResult.exceptionOrNull()?.let { error ->
            val transient = error is IOException || error is FirebaseFirestoreException && error.code in setOf(
                FirebaseFirestoreException.Code.UNAVAILABLE, FirebaseFirestoreException.Code.DEADLINE_EXCEEDED,
                FirebaseFirestoreException.Code.CANCELLED,
            )
            // Access-denied/unknown failures must not retain formerly readable content.
            if (!transient) allItems = emptyList()
        }
        val filteredItems = filterVisibleItems(allItems, isAdmin = isAdmin)
        _uiState.update {
            it.copy(
                items = filteredItems,
                isCatalogLoading = false,
                isLoggedIn = user != null,
                isAdmin = isAdmin,
                selectedItem = it.selectedItem?.let { selected ->
                    filteredItems.singleOrNull { item -> !selected.id.isNullOrBlank() && item.id == selected.id } ?: selected
                },
                errorMessage = when {
                    itemsResult.isFailure -> itemsResult.exceptionOrNull()?.message ?: "Die Kollektion konnte nicht geladen werden."
                    else -> null
                },
            )
        }
    }

    private fun observeStoreStatus() {
        storeStatusListener?.remove()
        storeStatusListener = merchStoreStatusRepository.observeStatus { result ->
            result.onSuccess { status ->
                _uiState.update { it.copy(isStoreOpen = status.isOpen) }
            }.onFailure { error ->
                postErrorToast(error.message ?: AppTextResolver.string(R.string.shop_error_store_status_load_failed))
            }
        }
    }

    override fun onCleared() {
        categoryListener?.remove()
        storeStatusListener?.remove()
        super.onCleared()
    }

    private fun applyVisibleItems() {
        _uiState.update {
            val visibleItems = filterVisibleItems(allItems, isAdmin = it.isAdmin)
            it.copy(
                items = visibleItems,
                selectedItem = it.selectedItem?.let { selected ->
                    visibleItems.singleOrNull { item -> !selected.id.isNullOrBlank() && item.id == selected.id } ?: selected
                },
            )
        }
    }

    private fun filterVisibleItems(items: List<MerchandiseItem>, isAdmin: Boolean): List<MerchandiseItem> {
        val activeItems = items.filter { item ->
            !item.isArchived && !item.source.trim().equals("shopify", ignoreCase = true) &&
                item.shopifyProductId.isNullOrBlank() &&
                item.variants.none { !it.shopifyVariantId.isNullOrBlank() }
        }
        val visibleItems = activeItems.filter { item ->
            isAdmin || (item.isVisibleInApp && (item.categoryId.isBlank() ||
                (categoryData.containsKey(item.categoryId) && categoryData[item.categoryId]?.get("isVisibleInApp") != false)))
        }.map { item ->
            val categoryName = categoryData[item.categoryId]?.get("name") as? String
            if (categoryName == null) item else item.copy(category = categoryName)
        }
        return visibleItems
            .sortedWith(
                compareBy<MerchandiseItem> { !it.featured }
                    .thenBy { it.sortOrder }
                    .thenBy { it.name.lowercase() },
            )
    }

    private fun postSuccessToast(
        message: String,
        isUpdatingStoreState: Boolean? = null,
        isSyncingCatalog: Boolean? = null,
    ) {
        _uiState.update { state ->
            state.copy(
                toastMessage = message,
                isErrorToast = false,
                isUpdatingStoreState = isUpdatingStoreState ?: state.isUpdatingStoreState,
                isSyncingCatalog = isSyncingCatalog ?: state.isSyncingCatalog,
            )
        }
    }

    private fun postErrorToast(
        message: String,
        isUpdatingStoreState: Boolean? = null,
        isSyncingCatalog: Boolean? = null,
    ) {
        _uiState.update { state ->
            state.copy(
                toastMessage = message,
                isErrorToast = true,
                isUpdatingStoreState = isUpdatingStoreState ?: state.isUpdatingStoreState,
                isSyncingCatalog = isSyncingCatalog ?: state.isSyncingCatalog,
            )
        }
    }

    private fun clearTransientMessages(clearError: Boolean, clearToast: Boolean) {
        _uiState.update { state ->
            state.copy(
                errorMessage = if (clearError) null else state.errorMessage,
                toastMessage = if (clearToast) null else state.toastMessage,
            )
        }
    }

}
