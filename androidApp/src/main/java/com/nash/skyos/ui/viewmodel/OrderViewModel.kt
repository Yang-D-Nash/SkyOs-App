package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.ListenerRegistration
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.repository.AndroidOrderRepository
import com.nash.skyos.ui.model.OrderUiState
import com.skydown.shared.model.Order
import com.skydown.shared.model.isPlatformOwner
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

class OrderViewModel : ViewModel() {
    private val orderService = AppContainer.orderService
    private val liveOrderRepository = AppContainer.orderRepository as? AndroidOrderRepository
    private val _uiState = MutableStateFlow(OrderUiState())
    val uiState: StateFlow<OrderUiState> = _uiState.asStateFlow()
    private var ordersListener: ListenerRegistration? = null
    private var contextGeneration = 0L
    private val auth = FirebaseAuth.getInstance()
    private var observedUID = auth.currentUser?.uid
    private val authListener = FirebaseAuth.AuthStateListener {
        if (it.currentUser?.uid != observedUID) {
            observedUID = it.currentUser?.uid
            contextGeneration++
            ordersListener?.remove()
            ordersListener = null
            _uiState.value = OrderUiState()
        }
    }

    init {
        auth.addAuthStateListener(authListener)
        viewModelScope.launch {
            var previousContext: Pair<String?, Boolean>? = null
            AppSessionStore.currentUser.collect { user ->
                val context = user?.id to (user?.isPlatformOwner == true)
                if (context != previousContext) {
                    previousContext = context
                    contextGeneration++
                    ordersListener?.remove()
                    ordersListener = null
                    _uiState.value = OrderUiState()
                    if (context.first != null && context.first == auth.currentUser?.uid) {
                        if (liveOrderRepository != null) observeOrders() else loadOrders()
                    }
                }
            }
        }
    }


    private suspend fun loadOrders() {
        val generation = contextGeneration
        val uid = auth.currentUser?.uid ?: return
        if (AppSessionStore.currentUser.value?.id != uid) return
        val canManageOrders = AppSessionStore.currentUser.value?.isPlatformOwner == true
        setOrdersLoading(canManageOrders)
        val result = orderService.loadOrders()
        if (generation != contextGeneration || auth.currentUser?.uid != uid ||
            AppSessionStore.currentUser.value?.id != uid ||
            (AppSessionStore.currentUser.value?.isPlatformOwner == true) != canManageOrders) return
        applyOrdersResult(result, canManageOrders)
    }

    private fun observeOrders() {
        ordersListener?.remove()
        val canManageOrders = AppSessionStore.currentUser.value?.isPlatformOwner == true
        val generation = contextGeneration
        val uid = auth.currentUser?.uid ?: return
        setOrdersLoading(canManageOrders)
        ordersListener = liveOrderRepository?.observeOrders { result ->
            if (generation != contextGeneration || auth.currentUser?.uid != uid ||
                AppSessionStore.currentUser.value?.id != uid ||
                (AppSessionStore.currentUser.value?.isPlatformOwner == true) != canManageOrders) return@observeOrders
            val currentCanManageOrders = AppSessionStore.currentUser.value?.isPlatformOwner == true
            applyOrdersResult(result, currentCanManageOrders)
        }
    }

    fun clearMessages() {
        _uiState.update { it.copy(errorMessage = null, successMessage = null) }
    }

    fun refreshOrders() {
        viewModelScope.launch {
            loadOrders()
        }
    }

    override fun onCleared() {
        auth.removeAuthStateListener(authListener)
        ordersListener?.remove()
        ordersListener = null
        super.onCleared()
    }

    private fun postError(message: String?) {
        _uiState.update {
            it.copy(
                errorMessage = message,
                successMessage = null,
            )
        }
    }

    private fun postSuccess(message: String) {
        _uiState.update {
            it.copy(
                errorMessage = null,
                successMessage = message,
            )
        }
    }

    private fun setOrdersLoading(canManageOrders: Boolean) {
        _uiState.update {
            it.copy(
                isLoading = true,
                canManageOrders = canManageOrders,
                errorMessage = null,
            )
        }
    }

    private fun applyOrdersResult(result: Result<List<Order>>, canManageOrders: Boolean) {
        _uiState.update {
            it.copy(
                isLoading = false,
                orders = result.getOrDefault(emptyList()),
                canManageOrders = canManageOrders,
                errorMessage = result.exceptionOrNull()?.message,
            )
        }
    }
}
