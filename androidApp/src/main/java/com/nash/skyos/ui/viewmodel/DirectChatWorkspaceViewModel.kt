package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.ViewModelStore

internal data class DirectChatWorkspaceAccount(val uid: String, val generation: Long)

/** One account's RAM-only workspace, retained by the Activity rather than a popped route. */
internal class DirectChatWorkspaceViewModel(
    private val currentAccount: () -> DirectChatWorkspaceAccount?,
    private val createModel: (String) -> DirectChatViewModel,
) : ViewModel() {
    private var account: DirectChatWorkspaceAccount? = null
    private var children = ViewModelStore()

    /** Only the root binds canonical account state; a stale destination cannot rebind this slot. */
    fun bindCurrentAccount() {
        val next = currentAccount()
        if (next == account) return
        val previous = children
        account = next
        children = ViewModelStore()
        previous.clear()
    }

    fun model(requested: DirectChatWorkspaceAccount?): DirectChatViewModel? {
        if (requested == null || requested != account || requested != currentAccount()) return null
        val factory = object : ViewModelProvider.Factory {
            @Suppress("UNCHECKED_CAST")
            override fun <T : ViewModel> create(modelClass: Class<T>): T = createModel(requested.uid) as T
        }
        return ViewModelProvider(children, factory)[DirectChatViewModel::class.java]
    }

    override fun onCleared() {
        account = null
        children.clear()
        super.onCleared()
    }
}
