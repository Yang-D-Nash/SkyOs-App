package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalInspectionMode
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import androidx.navigation.NavController
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.music.AndroidMusicPreviewPlayer
import com.nash.skyos.ui.model.MusicPreviewSession
import com.nash.skyos.ui.model.MusicPreviewEvent
import com.nash.skyos.ui.model.MusicPreviewIdentity
import com.nash.skyos.ui.model.MusicPreviewTransport
import com.nash.skyos.ui.model.MusicPreviewRootPolicy
import com.nash.skyos.ui.viewmodel.MusicPreviewSessionViewModel

val LocalMusicPreviewSession = staticCompositionLocalOf<MusicPreviewSession?> { null }

/** Root wires navigation only; this feature gate owns its policy and immediate destination observer. */
@Composable
fun MusicPreviewNavigationGate(session: MusicPreviewSession, navController: NavController, shellVisible: Boolean) {
    val currentShellVisible by rememberUpdatedState(shellVisible)
    DisposableEffect(session, navController) {
        val listener = NavController.OnDestinationChangedListener { _, destination, _ ->
            session.setMediaRootVisible(MusicPreviewRootPolicy.isMediaRoot(destination.route, currentShellVisible))
        }
        navController.addOnDestinationChangedListener(listener)
        onDispose {
            navController.removeOnDestinationChangedListener(listener)
            session.setMediaRootVisible(false)
        }
    }
    SideEffect {
        session.setMediaRootVisible(MusicPreviewRootPolicy.isMediaRoot(navController.currentDestination?.route, shellVisible))
    }
}

/** Called ABOVE NavHost: LocalLifecycleOwner is the Activity, never the changing route entry. */
@Composable
fun rememberAppMusicPreviewSession(): MusicPreviewSession {
    val context = LocalContext.current.applicationContext
    val owner: MusicPreviewSessionViewModel = viewModel(key = "music.preview.session", factory = remember(context) {
        viewModelFactory { initializer { MusicPreviewSessionViewModel(AndroidMusicPreviewPlayer(context)) {
            AppSessionStore.sessionGeneration.value
        } } }
    })
    val accountGeneration by AppSessionStore.sessionGeneration.collectAsState()
    LaunchedEffect(owner, accountGeneration) { owner.session.bindAccount(accountGeneration) }
    val lifecycle = LocalLifecycleOwner.current.lifecycle
    DisposableEffect(owner, lifecycle) {
        owner.session.setForeground(lifecycle.currentState.isAtLeast(Lifecycle.State.STARTED))
        val observer = LifecycleEventObserver { _, event ->
            when (event) {
                Lifecycle.Event.ON_START -> owner.session.setForeground(true)
                Lifecycle.Event.ON_STOP -> owner.session.setForeground(false)
                else -> Unit
            }
        }
        lifecycle.addObserver(observer)
        onDispose { lifecycle.removeObserver(observer); owner.session.setForeground(false) }
    }
    return owner.session
}

/** Production borrows the injected owner. Standalone screens share their ViewModelStore; previews do no IO. */
@Composable
fun rememberMusicPreviewSession(): MusicPreviewSession {
    LocalMusicPreviewSession.current?.let { return it }
    if (LocalInspectionMode.current) return remember { MusicPreviewSession(PreviewOnlyTransport()) }
    return rememberAppMusicPreviewSession()
}

private class PreviewOnlyTransport : MusicPreviewTransport {
    override fun start(identity: MusicPreviewIdentity, positionMillis: Long, observer: (MusicPreviewEvent) -> Unit) = Unit
    override fun resume(observer: (MusicPreviewEvent) -> Unit) = Unit
    override fun pause() = Unit
    override fun positionMillis() = 0L
    override fun clear() = Unit
    override fun close() = Unit
}
