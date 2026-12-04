package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.AppSessionStore
import com.skydown.shared.model.UserRole
import com.skydown.shared.model.isPlatformOwner
import com.skydown.shared.model.resolvedAiHistoryRetentionDays
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class AiKnowledgeUiState(
    val retentionDays: Int = UserRole.User.defaultAiHistoryRetentionDays,
    val isOwner: Boolean = false,
    val isDisabling: Boolean = false,
    val disableFailed: Boolean = false,
)

/**
 * „Das weiß die KI über dich“ (Owner 04.12.2026): Konto-Fakten (Verlaufsdauer, Owner) und das Ausschalten der KI.
 * Ausschalten nur für das Konto, mit dem es begonnen wurde (iOS: AIKnowledgeView → AuthManager).
 */
class AiKnowledgeViewModel : ViewModel() {
    private val _uiState = MutableStateFlow(AiKnowledgeUiState())
    val uiState: StateFlow<AiKnowledgeUiState> = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            AppContainer.currentUser.collect { user ->
                _uiState.update {
                    it.copy(
                        retentionDays = user?.resolvedAiHistoryRetentionDays ?: UserRole.User.defaultAiHistoryRetentionDays,
                        isOwner = user?.isPlatformOwner == true,
                    )
                }
            }
        }
    }

    fun disableAi(onDisabled: () -> Unit) {
        if (_uiState.value.isDisabling) return
        val uid = AppContainer.currentUser.value?.id?.takeIf { it.isNotBlank() } ?: return
        val lease = AppSessionStore.captureSession(uid) ?: return
        _uiState.update { it.copy(isDisabling = true, disableFailed = false) }
        viewModelScope.launch {
            val result = runCatching { AppContainer.authService.updateCurrentAiAccessEnabled(false).getOrThrow() }
            if (!AppSessionStore.isCurrent(lease)) {
                _uiState.update { it.copy(isDisabling = false) }
                return@launch
            }
            if (result.isSuccess && result.getOrNull()?.id == uid) {
                runCatching { AppContainer.refreshCurrentUser() }
                _uiState.update { it.copy(isDisabling = false) }
                onDisabled()
            } else {
                _uiState.update { it.copy(isDisabling = false, disableFailed = true) }
            }
        }
    }

    fun dismissError() = _uiState.update { it.copy(disableFailed = false) }
}
