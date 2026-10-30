package com.nash.skyos.ui.screen

import androidx.compose.runtime.Composable
import androidx.compose.runtime.key
import androidx.compose.runtime.remember
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.data.repository.FirebaseSupportChatRepository
import com.nash.skyos.ui.viewmodel.SupportChatViewModel

/** Scope support state to both account and queue; never reuse one account's ticket state. */
@Composable
fun SupportChatDestination(uid: String, mode: String, onClose: () -> Unit) {
    key(uid, mode) {
        val repository = remember(uid) { FirebaseSupportChatRepository(uid) }
        val factory = remember(repository, mode) { object : ViewModelProvider.Factory {
            @Suppress("UNCHECKED_CAST")
            override fun <T : ViewModel> create(modelClass: Class<T>): T = SupportChatViewModel(repository, mode) as T
        } }
        val model: SupportChatViewModel = viewModel(key = "support:$uid:$mode", factory = factory)
    SupportChatScreen(model, mode, uid, onClose = onClose)
    }
}
