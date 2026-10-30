package com.nash.skyos.ui.screen

import androidx.compose.runtime.Composable
import androidx.compose.runtime.key
import androidx.compose.runtime.remember
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.data.repository.FirebaseChatAdministrationRepository
import com.nash.skyos.ui.viewmodel.ChatAdministrationViewModel

@Composable
fun ChatAdministrationDestination(uid: String, operations: Boolean, onOperations: () -> Unit,
    onSupport: () -> Unit, onClose: () -> Unit) {
    key(uid, operations) {
        val repository = remember(uid) { FirebaseChatAdministrationRepository(uid) }
        val factory = remember(repository) { object : ViewModelProvider.Factory {
            @Suppress("UNCHECKED_CAST")
            override fun <T : ViewModel> create(modelClass: Class<T>): T = ChatAdministrationViewModel(repository) as T
        } }
        val model: ChatAdministrationViewModel = viewModel(key = "chat-admin:$uid:$operations", factory = factory)
        if (operations) ChatOperationsScreen(model, onClose)
        else ChatAdministrationScreen(model, onOperations, onSupport, onClose)
    }
}
