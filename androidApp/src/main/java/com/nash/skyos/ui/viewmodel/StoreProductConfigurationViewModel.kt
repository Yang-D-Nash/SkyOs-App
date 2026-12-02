package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.google.firebase.auth.FirebaseAuth
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.OwnerOperationSession
import com.nash.skyos.data.StoreProductConfigurationRepository
import com.nash.skyos.model.StoreProductConfiguration
import com.nash.skyos.model.StoreProductEditor
import kotlinx.coroutines.launch

class StoreProductConfigurationViewModel : ViewModel() {
    private val session = OwnerOperationSession { FirebaseAuth.getInstance().currentUser?.uid }
    private val editor = StoreProductEditor(StoreProductConfigurationRepository(session)) { runCatching { session.validate() }.isSuccess }
    val state = editor.state
    init { viewModelScope.launch { AppSessionStore.sessionGeneration.collect { if (runCatching { session.validate() }.isFailure) editor.invalidate() } } }
    fun edit(value: StoreProductConfiguration) = editor.edit(value)
    fun load(discard: Boolean = false) { viewModelScope.launch { editor.load(discard) } }
    fun save() { viewModelScope.launch { editor.save() } }
    override fun onCleared() { editor.invalidate() }
}
