package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.google.firebase.firestore.ListenerRegistration
import com.google.firebase.firestore.FirebaseFirestore
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.AppCartStore
import com.nash.skyos.data.AppTextResolver
import com.nash.skyos.R
import com.nash.skyos.ui.model.ShopUiState
import com.skydown.shared.model.MerchandiseItem
import com.skydown.shared.model.isPlatformOwner
import com.skydown.shared.usecase.CartUseCase
import com.skydown.shared.usecase.MerchandiseVariantResolver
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

    fun clearError() {
        clearTransientMessages(clearError = true, clearToast = false)
    }

    fun clearToast() {
        clearTransientMessages(clearError = false, clearToast = true)
    }

    fun addSelectionToCart(
        item: MerchandiseItem,
        size: String,
        color: String?,
        quantity: Int,
    ): Result<Unit> {
        return runCatching {
            val variant = if (item.variants.isNotEmpty()) {
                MerchandiseVariantResolver.resolveVariant(
                    item = item,
                    size = size,
                    color = color,
                ).getOrThrow()
            } else {
                null
            }

            AppCartStore.update { currentItems ->
                CartUseCase.addItem(
                    currentItems = currentItems,
                    item = item,
                    size = size,
                    color = color,
                    quantity = quantity,
                    shopifyVariantId = variant?.shopifyVariantId,
                    catalogVariantId = variant?.id,
                    sku = variant?.sku,
                    unitPrice = variant?.price,
                )
            }

            postSuccessToast(AppTextResolver.string(R.string.shop_toast_added_to_cart))
        }.onFailure { error ->
            postErrorToast(error.message ?: AppTextResolver.string(R.string.shop_error_variant_add_failed))
        }
    }

    fun refresh() {
        viewModelScope.launch {
            refreshState()
        }
    }

    private suspend fun refreshState() {
        _uiState.update {
            it.copy(
                isCatalogLoading = true,
                errorMessage = null,
            )
        }
        val itemsResult = merchandiseService.loadItems()
        val user = AppContainer.currentUser.value
        val isAdmin = user?.isPlatformOwner == true
        val resolvedItems = itemsResult.getOrDefault(emptyList())
        allItems = resolvedItems
        // Firestore is authoritative, including an intentionally empty catalog.
        val filteredItems = filterVisibleItems(resolvedItems, isAdmin = isAdmin)
        _uiState.update {
            it.copy(
                items = filteredItems,
                isCatalogLoading = false,
                isLoggedIn = user != null,
                isAdmin = isAdmin,
                selectedItem = it.selectedItem?.let { selected ->
                    filteredItems.firstOrNull { item -> item.id == selected.id }
                },
                errorMessage = when {
                    filteredItems.isNotEmpty() -> null
                    itemsResult.isFailure -> itemsResult.exceptionOrNull()?.message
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
            it.copy(
                items = filterVisibleItems(allItems, isAdmin = it.isAdmin),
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
