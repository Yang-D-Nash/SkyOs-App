package com.nash.skyos.data

import com.skydown.shared.model.User
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

object AppSessionStore {
    private val _currentUser = MutableStateFlow<User?>(null)
    val currentUser: StateFlow<User?> = _currentUser.asStateFlow()
    private val _sessionGeneration = MutableStateFlow(0L)
    val sessionGeneration: StateFlow<Long> = _sessionGeneration.asStateFlow()
    @ConsistentCopyVisibility
    data class SessionLease internal constructor(val uid: String, internal val generation: Long)
    @Synchronized fun captureSession(uid: String): SessionLease? =
        if (_currentUser.value?.id == uid) SessionLease(uid, _sessionGeneration.value) else null
    @Synchronized fun isCurrent(lease: SessionLease): Boolean =
        _currentUser.value?.id == lease.uid && _sessionGeneration.value == lease.generation

    @Synchronized fun update(user: User?) {
        if (_currentUser.value?.id != user?.id || _currentUser.value?.email != user?.email ||
            _currentUser.value?.role != user?.role || _currentUser.value?.isAdmin != user?.isAdmin) {
            _sessionGeneration.value += 1
        }
        _currentUser.value = user
    }
}
