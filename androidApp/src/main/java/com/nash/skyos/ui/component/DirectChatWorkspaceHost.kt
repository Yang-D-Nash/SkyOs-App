package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.platform.LocalContext
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.DirectChatProfileCache
import com.nash.skyos.data.repository.FirebaseDirectChatRepository
import com.nash.skyos.ui.viewmodel.DirectChatViewModel
import com.nash.skyos.ui.viewmodel.DirectChatWorkspaceAccount
import com.nash.skyos.ui.viewmodel.DirectChatWorkspaceViewModel

internal class DirectChatWorkspaceBinding(
    private val owner: DirectChatWorkspaceViewModel,
    private val account: DirectChatWorkspaceAccount?,
) {
    fun model(uid: String): DirectChatViewModel? = owner.model(account?.takeIf { it.uid == uid })
}

/** Must be called above NavHost, where the Activity owns the single bounded workspace. */
@Composable
internal fun rememberAppDirectChatWorkspace(): DirectChatWorkspaceBinding {
    val generation by AppSessionStore.sessionGeneration.collectAsState()
    val appContext = LocalContext.current.applicationContext
    val owner: DirectChatWorkspaceViewModel = viewModel(key = "direct.chat.workspace", factory = remember {
        viewModelFactory { initializer {
            DirectChatWorkspaceViewModel(::currentDirectChatAccount) { uid ->
                DirectChatViewModel(FirebaseDirectChatRepository(uid, DirectChatProfileCache(appContext, uid)))
            }
        } }
    })
    // Bind before rendering destinations. Accessors additionally reject a newer canonical context.
    owner.bindCurrentAccount()
    return remember(owner, generation) { DirectChatWorkspaceBinding(owner, currentDirectChatAccount()) }
}

private fun currentDirectChatAccount(): DirectChatWorkspaceAccount? {
    val uid = AppSessionStore.currentUser.value?.id ?: return null
    val lease = AppSessionStore.captureSession(uid) ?: return null
    return DirectChatWorkspaceAccount(lease.uid, lease.generation)
}
